class Adoption < ApplicationRecord
  # pedido de adoção: a casa (address) e as preferências de quem quer adotar
  belongs_to :user
  belongs_to :address
  has_many :matches, dependent: :destroy

  # as opções de cada preferência; lista vazia = tanto faz
  ESPECIES = ["cachorro", "gato"]
  PORTES = ["pequeno", "médio", "grande"]
  IDADES = ["filhote", "adulto", "idoso"]
  DISTANCIAS = [5, 10, 20, 50, 100]
  # horas que a casa fica vazia num dia de semana: até 4, de 4 a 8, mais de 8
  HORAS_FORA = { 4 => "até 4 horas", 8 => "de 4 a 8 horas", 12 => "mais de 8 horas" }
  # cada companhia combina com uma energia do pet
  COMPANHIAS = { "sofa" => "calmo", "brincadeira" => "equilibrado", "aventura" => "agitado" }

  validates :tipo_moradia, presence: true
  before_validation :limpar_listas

  # o formulário manda "" junto com as caixinhas marcadas: tira os vazios
  def limpar_listas
    self.especies = especies.compact_blank
    self.portes = portes.compact_blank
    self.idades = idades.compact_blank
    self.companhias = companhias.compact_blank
  end

  # quanto o pet combina com esta casa, de 0 a 100
  def compatibilidade(pet)
    criterios(pet).sum { |criterio| criterio[:pontos] }.round
  end

  # verde a partir de 85%, caramelo de 60% a 84%, cinza abaixo
  def nivel(pet)
    porcentagem = compatibilidade(pet)
    if porcentagem >= 85
      "alto"
    elsif porcentagem >= 60
      "medio"
    else
      "baixo"
    end
  end

  # a frase embaixo da % no card: o que mais tirou pontos ou, se nada tirou, o que mais conta a favor
  def motivo(pet)
    com_texto = criterios(pet).select { |criterio| criterio[:texto] }
    perdeu = com_texto.reject { |criterio| criterio[:bom] }
    return perdeu.max_by { |criterio| criterio[:maximo] - criterio[:pontos] } if perdeu.any?

    com_texto.max_by { |criterio| criterio[:maximo] }
  end

  # os seis critérios da compatibilidade, somando 100 pontos.
  # cada um: pontos ganhos, pontos possíveis, frase (vazia quando não se aplica a esta casa) e se é bom
  def criterios(pet)
    [
      convivencia(20, tem_criancas, pet.convive_com_criancas, "convive com crianças"),
      convivencia(15, tem_cachorros, pet.convive_com_cachorros, "convive com cachorros"),
      convivencia(15, tem_gatos, pet.convive_com_gatos, "convive com gatos"),
      convivencia(15, tipo_moradia == "apartamento", pet.se_adapta_a_ape, "vive bem em apartamento"),
      criterio_sozinho(pet),
      criterio_energia(pet)
    ]
  end

  # nas mudanças, [""] quer dizer "tanto faz": lista vazia não é enviada pelo formulário

  # os filtros ativos na barra da lista de pets: [texto, mudança que tira esse filtro]
  def filtros_ativos
    ou = { two_words_connector: " ou ", last_word_connector: " ou " }
    lista = []
    lista << [especies.first.capitalize, { especies: [""] }] if especies.size == 1
    lista << [rotulo_porte, { portes: [""] }] if portes.any? && especies != ["gato"]
    lista << [idades.to_sentence(ou).capitalize, { idades: [""] }] if idades.any?
    lista << ["Até #{distancia_maxima || 10} km", { distancia_maxima: 100 }] if distancia_maxima.to_i < 100
    lista
  end

  # os pets disponíveis que combinam com as preferências deste pedido
  def pets_que_combinam
    pets = Pet.where(status: "disponível")
    pets = pets.where(especie: especies) if especies.any?
    # porte só vale para cachorro: os gatos aparecem de todos os tamanhos
    pets = pets.where(porte: portes).or(pets.where(especie: "gato")) if portes.any?
    pets = pets.where(idade: idades) if idades.any?
    # cachorro grande não aparece para quem mora em apartamento
    pets = pets.where.not(especie: "cachorro", porte: "grande") if tipo_moradia == "apartamento"
    # só os pets de quem mora dentro da distância escolhida (100 = qualquer distância, sem limite)
    if address.geocoded? && distancia_maxima.to_i < 100
      perto = Address.near([address.latitude, address.longitude], distancia_maxima || 10)
      pets = pets.where(user_id: perto.map(&:user_id))
    end
    pets
  end

  # quando nenhum pet combina: as mudanças de uma preferência só que trazem algum pet
  # cada sugestão é [texto do botão, mudança, quantos pets aparecem]
  def sugestoes
    mudancas = []
    # distância: o primeiro raio maior que já mostra algum pet
    km = [10, 20, 50, 100].find { |raio| raio > (distancia_maxima || 10) && com(distancia_maxima: raio).pets_que_combinam.any? }
    mudancas << [km == 100 ? "Buscar em qualquer distância" : "Buscar até #{km} km", { distancia_maxima: km }] if km
    mudancas << ["Aceitar qualquer porte", { portes: [""] }] if portes.any?
    mudancas << ["Aceitar qualquer idade", { idades: [""] }] if idades.any?
    mudancas << ["Ver cachorros e gatos", { especies: [""] }] if especies.any?

    sugestoes = mudancas.map { |texto, mudanca| [texto, mudanca, com(mudanca).pets_que_combinam.count] }
    sugestoes.select { |_texto, _mudanca, total| total.positive? }
  end

  # "Porte médio" quando só aparecem cachorros; "Cachorro de porte médio" quando gatos também aparecem
  def rotulo_porte
    ou = { two_words_connector: " ou ", last_word_connector: " ou " }
    especies == ["cachorro"] ? "Porte #{portes.to_sentence(ou)}" : "Cachorro de porte #{portes.to_sentence(ou)}"
  end

  private

  # crianças, cachorros, gatos e apartamento: sem isso em casa, não conta.
  # com isso em casa: o pet ganha tudo se a chave do cadastro está ligada e metade se não se sabe
  def convivencia(maximo, tem_em_casa, pet_convive, texto)
    if !tem_em_casa
      { pontos: maximo, maximo: maximo, texto: nil, bom: true }
    elsif pet_convive
      { pontos: maximo, maximo: maximo, texto: texto.capitalize, bom: true }
    else
      { pontos: maximo / 2.0, maximo: maximo, texto: "Não se sabe se #{texto}", bom: false }
    end
  end

  # quantas horas a casa fica vazia × quanto tempo o pet fica bem sozinho
  def criterio_sozinho(pet)
    maximo = 20
    precisa = HORAS_FORA.keys.index(horas_fora).to_i
    aguenta = Pet::FICA_SOZINHO.keys.index(pet.fica_sozinho)
    if precisa.zero?
      { pontos: maximo, maximo: maximo, texto: nil, bom: true }
    elsif aguenta.nil?
      { pontos: maximo / 2.0, maximo: maximo, texto: "Não se sabe se fica bem sozinho", bom: false }
    elsif aguenta >= precisa
      { pontos: maximo, maximo: maximo, texto: "Fica bem sozinho", bom: true }
    else
      pontos = precisa - aguenta == 1 ? maximo / 2.0 : 0
      { pontos: pontos, maximo: maximo, texto: "Não gosta de ficar muito sozinho", bom: false }
    end
  end

  # a energia do pet × a companhia que a pessoa procura (pode ser mais de uma)
  def criterio_energia(pet)
    maximo = 15
    procura = companhias.map { |companhia| Pet::ENERGIAS.index(COMPANHIAS[companhia]) }.compact
    energia = Pet::ENERGIAS.index(pet.energia)
    if procura.empty?
      { pontos: maximo, maximo: maximo, texto: nil, bom: true }
    elsif energia.nil?
      { pontos: maximo / 2.0, maximo: maximo, texto: "Não se sabe como é a energia", bom: false }
    else
      distancia = procura.map { |indice| (indice - energia).abs }.min
      if distancia.zero?
        { pontos: maximo, maximo: maximo, texto: Pet::FRASE_ENERGIA[pet.energia], bom: true }
      else
        texto = energia > procura.max ? "Tem mais energia do que você procura" : "Tem menos energia do que você procura"
        { pontos: distancia == 1 ? maximo / 2.0 : 0, maximo: maximo, texto: texto, bom: false }
      end
    end
  end

  # uma cópia deste pedido, sem salvar, com uma preferência trocada
  def com(mudanca)
    copia = dup
    copia.assign_attributes(mudanca)
    copia.limpar_listas
    copia
  end
end
