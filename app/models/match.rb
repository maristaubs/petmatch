class Match < ApplicationRecord
  # quem quer adotar é adoption.user; quem cuida é pet.user
  # status: "pendente" (esperando quem cuida), "aceito" (aprovada; depois vem a visita),
  # "recusado" (não aprovada), "adotado" (o pet foi para a casa de quem pediu),
  # "não confirmado" (depois da visita, a adoção não seguiu) ou "encerrado" (o pet foi adotado por outra pessoa)
  belongs_to :adoption
  belongs_to :pet
  has_many :notifications, dependent: :destroy

  validate :limite_de_solicitacoes, on: :create
  validates :pet, uniqueness: { scope: :adoption, message: "Você já enviou uma solicitação de adoção para este pet." }

  # a visita já passou e quem cuida ainda não contou como foi
  def visita_feita?
    status == "aceito" && data_visita.present? && data_visita < Time.current
  end

  # as etapas da linha do tempo: [classe, título, detalhe]
  # classe: "feito", "agora", "futuro" ou "parou"
  def etapas(para_quem_cuida = false)
    enviada = ["feito", para_quem_cuida ? "Solicitação recebida" : "Solicitação enviada", dia(created_at)]
    adocao_futura = ["futuro", "Adoção", "Depois da visita"]
    # quem cuida vê "Sua resposta"; quem adota vê o nome de quem cuida
    resposta = para_quem_cuida ? "Sua resposta" : "Resposta de #{pet.user.nome_publico.split.first}"
    esperando = para_quem_cuida ? "Esperando você" : "Esperando #{pet.user.nome_publico.split.first}"

    case status
    when "pendente"
      [enviada, ["agora", resposta, "Esperando"], ["futuro", "Visita", "Depois da aprovação"], adocao_futura]
    when "recusado"
      [enviada, ["parou", "Não aprovada", dia(respondido_em)]]
    when "aceito"
      visita = if data_visita.nil?
        ["agora", "Visita", "Escolha o dia"]
      elsif visita_feita?
        ["feito", "Visita", dia(data_visita)]
      else
        ["agora", "Visita", "#{dia(data_visita)} às #{data_visita.hour}h"]
      end
      adocao = visita_feita? ? ["agora", "Adoção", esperando] : adocao_futura
      [enviada, ["feito", "Aprovada", dia(respondido_em)], visita, adocao]
    when "adotado"
      [enviada, ["feito", "Aprovada", dia(respondido_em)], ["feito", "Visita", dia(data_visita)], ["feito", "Adoção", dia(updated_at)]]
    when "não confirmado"
      [enviada, ["feito", "Aprovada", dia(respondido_em)], ["feito", "Visita", dia(data_visita)], ["parou", "Não confirmada", dia(updated_at)]]
    when "encerrado"
      [enviada, ["parou", "Encerrada", dia(updated_at)]]
    when "cancelado"
      [enviada, ["parou", "Cancelada", dia(updated_at)]]
    else
      [enviada]
    end
  end

  private

  # "Hoje", "Ontem" ou "17/12"
  def dia(data)
    return "" if data.nil?
    return "Hoje" if data.to_date == Date.current
    return "Ontem" if data.to_date == Date.yesterday

    data.strftime("%d/%m")
  end

  def limite_de_solicitacoes
    return unless adoption&.user&.no_limite_de_solicitacoes?

    errors.add(:base, "Você já tem 3 solicitações de adoção esperando resposta. Quando uma delas for respondida, pode enviar outra.")
  end
end
