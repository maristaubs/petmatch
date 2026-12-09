class Notification < ApplicationRecord
  # user = quem recebe o aviso; clicar leva para a tela do match
  belongs_to :user
  belongs_to :match

  validates :texto, presence: true
end
