class Adoption < ApplicationRecord
  # pedido de adoção: a casa (address) e as preferências de quem quer adotar
  belongs_to :user
  belongs_to :address
  has_many :matches, dependent: :destroy

  validates :especie_procurada, :porte_procurado, :tipo_moradia, presence: true

  # as preferências para mostrar no topo da lista de pets, sem as respostas "tanto faz"
  # ex.: ["Gato", "Adulto", "Até 10 km"]
  def preferencias
    lista = []
    lista << especie_procurada.capitalize unless especie_procurada == "tanto faz"
    lista << "Porte #{porte_procurado}" unless porte_procurado == "tanto faz"
    lista << idade_procurada.capitalize unless idade_procurada == "tanto faz"
    lista << "Até #{distancia_maxima || 10} km"
    lista
  end

  # os pets disponíveis que combinam com as preferências deste pedido
  def pets_que_combinam
    pets = Pet.where(status: "disponível")
    pets = pets.where(especie: especie_procurada) unless especie_procurada == "tanto faz"
    # porte só vale para cachorro: os gatos aparecem de todos os tamanhos
    unless porte_procurado == "tanto faz"
      pets = pets.where(porte: porte_procurado).or(pets.where(especie: "gato"))
    end
    pets = pets.where(idade: idade_procurada) unless idade_procurada == "tanto faz"
    # cachorro grande não aparece para quem mora em apartamento
    pets = pets.where.not(especie: "cachorro", porte: "grande") if tipo_moradia == "apartamento"
    # só os pets de quem mora dentro da distância escolhida
    if address.geocoded?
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
    mudancas << ["Aceitar qualquer porte", { porte_procurado: "tanto faz" }] unless porte_procurado == "tanto faz"
    mudancas << ["Aceitar qualquer idade", { idade_procurada: "tanto faz" }] unless idade_procurada == "tanto faz"
    mudancas << ["Ver cachorros e gatos", { especie_procurada: "tanto faz" }] unless especie_procurada == "tanto faz"

    sugestoes = mudancas.map { |texto, mudanca| [texto, mudanca, com(mudanca).pets_que_combinam.count] }
    sugestoes.select { |_texto, _mudanca, total| total.positive? }
  end

  private

  # uma cópia deste pedido, sem salvar, com uma preferência trocada
  def com(mudanca)
    copia = dup
    copia.assign_attributes(mudanca)
    copia
  end
end
