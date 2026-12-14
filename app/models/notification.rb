class Notification < ApplicationRecord
  # user = quem recebe o aviso; clicar leva para a tela do match
  belongs_to :user
  belongs_to :match

  validates :texto, presence: true

  # aviso novo: atualiza o sininho de quem recebe, sem recarregar a página
  after_create_commit do
    broadcast_replace_to [user, :avisos], target: "avisos", partial: "shared/avisos", locals: { user: user }
  end
end
