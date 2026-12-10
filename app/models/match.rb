class Match < ApplicationRecord
  # quem quer adotar é adoption.user; quem cuida é pet.user
  # status: "pendente" (esperando quem cuida), "aceito" (aprovada), "recusado" (não aprovada),
  # "adotado" (o pet foi para a casa de quem pediu) ou "encerrado" (o pet foi adotado por outra pessoa)
  belongs_to :adoption
  belongs_to :pet
  has_many :notifications, dependent: :destroy

  validate :limite_de_solicitacoes, on: :create
  validates :pet, uniqueness: { scope: :adoption, message: "Você já enviou uma solicitação de adoção para este pet." }

  private

  def limite_de_solicitacoes
    return unless adoption&.user&.no_limite_de_solicitacoes?

    errors.add(:base, "Você já tem 3 solicitações de adoção esperando resposta. Quando uma delas for respondida, pode enviar outra.")
  end
end
