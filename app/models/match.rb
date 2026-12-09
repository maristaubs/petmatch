class Match < ApplicationRecord
  # quem quer adotar é adoption.user; quem cuida é pet.user
  # status: "pendente" (esperando quem cuida), "aceito" ou "recusado"
  belongs_to :adoption
  belongs_to :pet
  has_many :notifications, dependent: :destroy

  validates :pet, uniqueness: { scope: :adoption, message: "Você já enviou uma solicitação de adoção para este pet." }
end
