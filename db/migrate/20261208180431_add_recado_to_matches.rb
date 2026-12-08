class AddRecadoToMatches < ActiveRecord::Migration[8.1]
  def change
    add_column :matches, :recado, :text
  end
end
