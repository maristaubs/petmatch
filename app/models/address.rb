class Address < ApplicationRecord
  belongs_to :user
  has_many :adoptions, dependent: :destroy

  # "rua são bento" vira "Rua São Bento"; "de", "da", "do"... ficam minúsculas
  PALAVRAS_PEQUENAS = ["de", "da", "do", "das", "dos", "e"]
  before_validation :arrumar_maiusculas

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

  def arrumar_maiusculas
    self.rua = com_maiusculas(rua)
    self.cidade = com_maiusculas(cidade)
  end

  def completo
    "#{rua}, #{numero}, #{cidade}"
  end

  private

  # só a primeira letra de cada palavra muda: o que já está em maiúscula (SP, JK) fica igual
  def com_maiusculas(texto)
    return texto if texto.blank?

    palavras = texto.strip.split
    palavras.each_with_index.map do |palavra, i|
      if i > 0 && PALAVRAS_PEQUENAS.include?(palavra.downcase)
        palavra.downcase
      else
        palavra[0].upcase + palavra[1..]
      end
    end.join(" ")
  end
end
