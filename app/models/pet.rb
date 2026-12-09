
class Pet < ApplicationRecord
  belongs_to :user

  has_many :matches, dependent: :destroy
  has_many :favorites, dependent: :destroy
  has_many_attached :photos

  validates :nome, :especie, :sexo, :idade, :personalidade, presence: true

  validates :porte,
            presence: true,
            if: -> { especie == "cachorro" }

  validate :must_have_at_least_one_photo

  before_save { self.porte = nil if especie == "gato" }

  def endereco
    user.addresses.first
  end

  def descricao
    partes = [especie.capitalize, sexo, idade]
    partes << "porte #{porte}" if porte.present? && especie == "cachorro"
    "#{partes.compact_blank.join(", ")}."
  end

  def artigo
    sexo == "fêmea" ? "a" : "o"
  end

  private

  def must_have_at_least_one_photo
    unless photos.attached?
      errors.add(:photos, "deve conter pelo menos uma foto")
    end
  end
end
