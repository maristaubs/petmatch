class Pet < ApplicationRecord
  # user = quem cuida do pet (ONG ou pessoa)
  belongs_to :user
  has_many :matches, dependent: :destroy

  validates :nome, :especie, :porte, presence: true

  # o pet fica no endereço de quem cuida dele
  def endereco
    user.addresses.first
  end
end
