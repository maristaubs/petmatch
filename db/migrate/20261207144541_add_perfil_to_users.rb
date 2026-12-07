class AddPerfilToUsers < ActiveRecord::Migration[8.1]
  def change
    add_column :users, :nome, :string
    add_column :users, :tipo, :string
    add_column :users, :nome_organizacao, :string
    add_column :users, :sobre, :text
    add_column :users, :cidade, :string
    add_column :users, :endereco, :string
    add_column :users, :especie_procurada, :string
    add_column :users, :porte_procurado, :string
    add_column :users, :idade_procurada, :string
    add_column :users, :tipo_moradia, :string
    add_column :users, :tem_criancas, :boolean
    add_column :users, :tem_cachorros, :boolean
    add_column :users, :tem_gatos, :boolean
    add_column :users, :distancia_maxima, :integer
  end
end
