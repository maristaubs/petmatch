class User < ApplicationRecord
  # Include default devise modules. Others available are:
  # :confirmable, :lockable, :timeoutable, :trackable and :omniauthable
  devise :database_authenticatable, :registerable,
         :recoverable, :rememberable, :validatable

  # só existe se o usuário for uma ONG
  has_one :organization, dependent: :destroy
  has_many :addresses, dependent: :destroy
  has_many :adoptions, dependent: :destroy
  has_many :matches, through: :adoptions
  has_many :pets, dependent: :destroy
  has_many :notifications, dependent: :destroy
  has_many :favorites, dependent: :destroy
  # foto de perfil (para ONG, o logo)
  has_one_attached :photo

  DIAS_DA_SEMANA = ["domingo", "segunda", "terça", "quarta", "quinta", "sexta", "sábado"]

  # horário de visita: pelo menos um dia e o fim depois do começo
  validates :dias_visita, presence: { message: "marque pelo menos um dia" }, if: -> { visita_das.present? }
  validates :visita_ate, comparison: { greater_than: :visita_das, message: "tem que ser depois do começo" }, if: -> { visita_das.present? }
  validate :cada_dia_termina_depois_de_comecar, unless: :mesmo_horario

  # cada conta é de um jeito só, escolhido ao criar a conta:
  # "adotar" (quer adotar) ou "cuidar" (ONG ou pessoa que doa pets)
  # cada pessoa tem uma casa só (as respostas de "Quero adotar") e um endereço só.
  # contas antigas podem ter mais de um: vale o último
  def casa
    adoptions.last
  end

  def endereco
    casa&.address || addresses.last
  end

  def cuida_de_pets?
    perfil == "cuidar"
  end

  def adota?
    perfil == "adotar"
  end

  # próximos horários livres para visita (14 dias), de hora em hora dentro da janela.
  # PROVISÓRIO, para os testes do grupo: começa hoje (os horários que já passaram somem na tela).
  # Depois volta para Date.tomorrow, para quem cuida saber da visita com um dia de antecedência
  def horarios_livres
    return [] if dias_visita.empty?

    horarios = []
    (Date.today..Date.today + 14).each do |dia|
      das, ate = horas_do_dia(DIAS_DA_SEMANA[dia.wday])
      next if das.nil? || ate.nil?

      (das...ate).each do |hora|
        horarios << Time.zone.local(dia.year, dia.month, dia.day, hora)
      end
    end
    horarios
  end

  # [começo, fim] da visita num dia da semana, ou nil se o dia não recebe visita
  def horas_do_dia(dia)
    return nil unless dias_visita.include?(dia)

    mesmo_horario ? [visita_das, visita_ate] : horas_por_dia[dia]
  end

  # "Sábado e domingo, das 10h às 16h" ou, com horário por dia, "Quarta das 14h às 18h · Sábado das 9h às 12h"
  def horarios_resumo
    return nil if dias_visita.empty?

    # na ordem da semana: "sábado e domingo" vira "domingo e sábado"
    dias = DIAS_DA_SEMANA & dias_visita
    unless mesmo_horario
      partes = dias.map do |dia|
        das, ate = horas_do_dia(dia)
        "#{dia.capitalize} das #{das}h às #{ate}h"
      end
      return partes.join(" · ")
    end

    dias = dias.size > 1 ? "#{dias[0..-2].join(", ")} e #{dias.last}" : dias.first
    "#{dias.capitalize}, das #{visita_das}h às #{visita_ate}h"
  end

  # no máximo 3 solicitações esperando resposta ao mesmo tempo
  LIMITE_DE_SOLICITACOES = 3

  def no_limite_de_solicitacoes?
    matches.where(status: "pendente").count >= LIMITE_DE_SOLICITACOES
  end

  # nome que aparece para os outros: o da ONG, se tiver, ou o da pessoa
  def nome_publico
    organization ? organization.nome : nome
  end

  private

  def cada_dia_termina_depois_de_comecar
    dias_visita.each do |dia|
      das, ate = horas_por_dia[dia]
      errors.add(:horas_por_dia, "#{dia}: o fim tem que ser depois do começo") if das.nil? || ate.nil? || ate <= das
    end
  end
end
