class Pet < ApplicationRecord
  # user = quem cuida do pet (ONG ou pessoa)
  belongs_to :user

  has_many :matches, dependent: :destroy
  has_many :favorites, dependent: :destroy
  has_many_attached :photos

  # quanto tempo fica bem sozinho (vazio = não se sabe)
  FICA_SOZINHO = { "ate_2h" => "Até 2 horas", "meio_periodo" => "Meio período", "dia_todo" => "O dia todo" }
  ENERGIAS = ["calmo", "equilibrado", "agitado"]
  # frase do card quando a energia é a que a pessoa procura
  FRASE_ENERGIA = { "calmo" => "Perfil de sofá e colo", "equilibrado" => "Gosta de brincar todo dia", "agitado" => "Muita energia para aventura" }

  validates :nome, :especie, :sexo, :idade, :personalidade, presence: true
  # porte é só de cachorro
  validates :porte, presence: true, if: -> { especie == "cachorro" }
  validate :must_have_at_least_one_photo

  before_save { self.porte = nil if especie == "gato" }
  # "Não sei" chega vazio do formulário
  before_save { self.fica_sozinho = nil if fica_sozinho.blank? }

  # o pet fica no endereço de quem cuida dele
  def endereco
    user.endereco
  end

  # frase do topo da página do pet, pulando o que estiver vazio
  # ex.: "Cachorro, macho, adulto, porte pequeno."
  def descricao
    partes = [especie.capitalize, sexo, idade]
    partes << "porte #{porte}" if porte.present? && especie == "cachorro"
    "#{partes.compact_blank.join(", ")}."
  end

  # "a" para fêmea, "o" para macho: "Quer adotar a Mel?", "Quer adotar o Caramelo?"
  def artigo
    sexo == "fêmea" ? "a" : "o"
  end

  # adotado: sai da lista de pets e as outras solicitações abertas são encerradas,
  # com aviso para quem pediu. match_adotado = a solicitação de quem levou o pet (se veio pelo app)
  def marcar_como_adotado(match_adotado = nil)
    update(status: "adotado")
    abertos = matches.where(status: ["pendente", "aceito"])
    abertos = abertos.where.not(id: match_adotado.id) if match_adotado
    abertos.each do |match|
      match.update(status: "encerrado")
      Notification.create(user: match.adoption.user, match: match,
                          texto: "#{artigo.upcase} #{nome} já encontrou uma casa. Sua solicitação de adoção foi encerrada.")
    end
  end

  # depois de uma visita que não virou adoção: volta para a lista,
  # a não ser que outra pessoa já tenha visita marcada
  def voltar_para_a_lista
    outra_visita = matches.where(status: "aceito").where.not(data_visita: nil).exists?
    update(status: outra_visita ? "visita marcada" : "disponível")
  end

  private

  def must_have_at_least_one_photo
    unless photos.attached?
      errors.add(:photos, "deve conter pelo menos uma foto")
    end
  end
end
