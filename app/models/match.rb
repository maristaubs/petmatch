class Match < ApplicationRecord
  # user = quem quer adotar; quem cuida é pet.user
  belongs_to :user
  belongs_to :pet
end
