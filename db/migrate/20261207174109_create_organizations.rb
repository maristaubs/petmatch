class CreateOrganizations < ActiveRecord::Migration[8.1]
  def change
    create_table :organizations do |t|
      t.references :user, null: false, foreign_key: true
      t.string :nome
      t.text :sobre

      t.timestamps
    end
  end
end
