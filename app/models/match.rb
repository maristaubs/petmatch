class Match < ApplicationRecord
  # quem quer adotar é adoption.user; quem cuida é pet.user
  # status: "pendente" (esperando quem cuida), "aceito" ou "recusado"
  belongs_to :adoption
  belongs_to :pet

  validates :pet, uniqueness: { scope: :adoption, message: "já recebeu um pedido seu" }
end
