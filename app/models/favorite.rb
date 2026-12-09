class Favorite < ApplicationRecord
  # pet salvo para ver depois, antes de fazer o pedido
  belongs_to :user
  belongs_to :pet

  validates :pet, uniqueness: { scope: :user }
end
