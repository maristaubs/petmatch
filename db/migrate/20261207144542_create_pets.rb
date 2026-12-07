class CreatePets < ActiveRecord::Migration[8.1]
  def change
    create_table :pets do |t|
      t.references :user, null: false, foreign_key: true
      t.string :nome
      t.string :especie
      t.string :porte
      t.integer :idade
      t.string :sexo
      t.text :personalidade
      t.boolean :vacinado
      t.boolean :castrado
      t.boolean :vermifugado
      t.boolean :convive_com_criancas
      t.boolean :convive_com_cachorros
      t.boolean :convive_com_gatos
      t.boolean :se_adapta_a_ape
      t.string :status

      t.timestamps
    end
  end
end
