class TrocaUserPorAdoptionEmMatches < ActiveRecord::Migration[8.1]
  # O match agora liga um pedido de adoção a um pet
  def change
    remove_reference :matches, :user, null: false, foreign_key: true
    add_reference :matches, :adoption, null: false, foreign_key: true
  end
end
