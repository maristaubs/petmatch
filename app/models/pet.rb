class Pet < ApplicationRecord
  # user = quem cuida do pet (ONG ou pessoa)
  belongs_to :user
  has_many :matches, dependent: :destroy

  validates :nome, :especie, :porte, presence: true
end
