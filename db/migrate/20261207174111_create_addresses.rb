class CreateAddresses < ActiveRecord::Migration[8.1]
  def change
    create_table :addresses do |t|
      t.references :user, null: false, foreign_key: true
      t.string :rua
      t.string :numero
      t.string :cidade
      t.string :cep

      t.timestamps
    end
  end
end
