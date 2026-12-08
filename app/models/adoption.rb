class Adoption < ApplicationRecord
  # pedido de adoção: a casa (address) e as preferências de quem quer adotar
  belongs_to :user
  belongs_to :address
  has_many :matches, dependent: :destroy

  validates :especie_procurada, :porte_procurado, :tipo_moradia, presence: true

  # frase do topo da lista de pets, sem as respostas "tanto faz"
  # ex.: "Gato, porte pequeno, até 10 km de Rua X, 800, São Paulo."
  def resumo
    partes = []
    partes << especie_procurada.capitalize unless especie_procurada == "tanto faz"
    partes << "porte #{porte_procurado}" unless porte_procurado == "tanto faz"
    partes << idade_procurada unless idade_procurada == "tanto faz"
    partes << "até #{distancia_maxima || 10} km de #{address.completo}"
    "#{partes.join(", ").upcase_first}."
  end
end
