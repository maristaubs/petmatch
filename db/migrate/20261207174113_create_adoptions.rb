class CreateAdoptions < ActiveRecord::Migration[8.1]
  def change
    create_table :adoptions do |t|
      t.references :user, null: false, foreign_key: true
      t.references :address, null: false, foreign_key: true
      t.string :especie_procurada
      t.string :porte_procurado
      t.string :idade_procurada
      t.string :tipo_moradia
      t.boolean :tem_criancas
      t.boolean :tem_cachorros
      t.boolean :tem_gatos
      t.integer :distancia_maxima

      t.timestamps
    end
  end
end
