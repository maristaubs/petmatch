class Address < ApplicationRecord
  belongs_to :user
  has_many :adoptions, dependent: :destroy

  validates :rua, :numero, :cidade, :cep, presence: true
  # CEP: 8 números, com ou sem o hífen
  validates :cep, format: { with: /\A\d{5}-?\d{3}\z/, message: "precisa ter 8 números" }

  # transforma o endereço em latitude e longitude (só no Brasil)
  # com o CEP junto, o mapa não confunde ruas de mesmo nome em outras cidades
  geocoded_by :para_o_mapa, params: { countrycodes: "br" }
  after_validation :geocode, if: -> { latitude.blank? || rua_changed? || numero_changed? || cidade_changed? || cep_changed? }

  def para_o_mapa
    ["#{rua}, #{numero}", cep, cidade].compact_blank.join(", ")
  end

  def completo
    "#{rua}, #{numero}, #{cidade}"
  end
end
