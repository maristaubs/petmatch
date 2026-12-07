class RemovePerfilFromUsers < ActiveRecord::Migration[8.1]
  # O users fica só com email, senha e nome. O resto foi para organizations, addresses e adoptions.
  def change
    remove_column :users, :tipo, :string
    remove_column :users, :nome_organizacao, :string
    remove_column :users, :sobre, :text
    remove_column :users, :cidade, :string
    remove_column :users, :endereco, :string
    remove_column :users, :especie_procurada, :string
    remove_column :users, :porte_procurado, :string
    remove_column :users, :idade_procurada, :string
    remove_column :users, :tipo_moradia, :string
    remove_column :users, :tem_criancas, :boolean
    remove_column :users, :tem_cachorros, :boolean
    remove_column :users, :tem_gatos, :boolean
    remove_column :users, :distancia_maxima, :integer
  end
end
