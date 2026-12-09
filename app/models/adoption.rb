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

  validates :tipo_moradia, presence: true
  before_validation :limpar_listas

  # o formulário manda "" junto com as caixinhas marcadas: tira os vazios
  def limpar_listas
    self.especies = especies.compact_blank
    self.portes = portes.compact_blank
    self.idades = idades.compact_blank
  end

  # as preferências em pílulas no topo da lista de pets, sem o que for "tanto faz"
  # ex.: ["Cachorro", "Porte pequeno ou médio", "Adulto", "Até 10 km"]
  def preferencias
    ou = { two_words_connector: " ou ", last_word_connector: " ou " }
    lista = []
    lista << especies.first.capitalize if especies.size == 1
    lista << rotulo_porte if portes.any? && especies != ["gato"]
    lista << idades.to_sentence(ou).capitalize if idades.any?
    lista << (distancia_maxima.to_i >= 100 ? "Qualquer distância" : "Até #{distancia_maxima || 10} km")
    lista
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

  # uma cópia deste pedido, sem salvar, com uma preferência trocada
  def com(mudanca)
    copia = dup
    copia.assign_attributes(mudanca)
    copia.limpar_listas
    copia
  end
end
