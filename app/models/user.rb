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

  DIAS_DA_SEMANA = ["domingo", "segunda", "terça", "quarta", "quinta", "sexta", "sábado"]

  # horário de visita: pelo menos um dia e o fim depois do começo
  validates :dias_visita, presence: true, if: -> { visita_das.present? }
  validates :visita_ate, comparison: { greater_than: :visita_das }, if: -> { visita_das.present? }

  # ONG ou pessoa que já cadastrou pet para adoção
  def cuida_de_pets?
    organization.present? || pets.any?
  end

  # próximos horários livres para visita (14 dias), de hora em hora dentro da janela
  def horarios_livres
    return [] if dias_visita.empty? || visita_das.nil? || visita_ate.nil?

    horarios = []
    (Date.tomorrow..Date.today + 14).each do |dia|
      next unless dias_visita.include?(DIAS_DA_SEMANA[dia.wday])

      (visita_das...visita_ate).each do |hora|
        horarios << Time.zone.local(dia.year, dia.month, dia.day, hora)
      end
    end
    horarios
  end

  # nome que aparece para os outros: o da ONG, se tiver, ou o da pessoa
  def nome_publico
    organization ? organization.nome : nome
  end
end
