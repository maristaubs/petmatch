class Address < ApplicationRecord
  belongs_to :user
  has_many :adoptions, dependent: :destroy

  validates :rua, :numero, :cidade, presence: true

  # transforma o endereço em latitude e longitude (só no Brasil)
  geocoded_by :completo, params: { countrycodes: "br" }
  after_validation :geocode, if: -> { latitude.blank? }

  def completo
    "#{rua}, #{numero}, #{cidade}"
  end
end
