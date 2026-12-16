# uma conversa do chat do canto da tela: as perguntas de quem adota e as respostas da IA
class Conversation < ApplicationRecord
  belongs_to :user
  belongs_to :pet, optional: true
  has_many :messages, dependent: :destroy

  # a primeira pergunta, que dá nome à conversa na aba "Anteriores"
  def titulo
    messages.where(papel: "pessoa").first&.texto.to_s.truncate(60)
  end

  # "Hoje", "Ontem" ou "17/12", pelo dia da última mensagem
  def quando
    return "Hoje" if updated_at.to_date == Date.current
    return "Ontem" if updated_at.to_date == Date.yesterday

    updated_at.strftime("%d/%m")
  end
end
