class Match < ApplicationRecord
  # quem quer adotar é adoption.user; quem cuida é pet.user
  belongs_to :adoption
  belongs_to :pet
end
