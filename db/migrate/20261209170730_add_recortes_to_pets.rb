class AddRecortesToPets < ActiveRecord::Migration[8.1]
  def change
    add_column :pets, :recortes, :jsonb, default: {}, null: false
  end
end
