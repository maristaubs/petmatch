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

  # nome que aparece para os outros: o da ONG, se tiver, ou o da pessoa
  def nome_publico
    organization ? organization.nome : nome
  end
end
