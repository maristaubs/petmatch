class Address < ApplicationRecord
  belongs_to :user
  has_many :adoptions, dependent: :destroy

  validates :rua, :numero, :cidade, presence: true

  def completo
    "#{rua}, #{numero}, #{cidade}"
  end
end
