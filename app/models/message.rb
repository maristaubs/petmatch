# uma mensagem da conversa: papel "pessoa" (quem adota perguntou) ou "assistente" (a IA respondeu)
class Message < ApplicationRecord
  belongs_to :conversation, touch: true

  validates :papel, inclusion: { in: ["pessoa", "assistente"] }
  validates :texto, presence: true
end
