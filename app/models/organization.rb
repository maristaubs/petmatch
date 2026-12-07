class Organization < ApplicationRecord
  belongs_to :user

  validates :nome, presence: true
end
