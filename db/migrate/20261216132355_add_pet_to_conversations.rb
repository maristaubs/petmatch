class AddPetToConversations < ActiveRecord::Migration[8.1]
  def change
     add_reference :conversations, :pet, foreign_key: true
  end
end
