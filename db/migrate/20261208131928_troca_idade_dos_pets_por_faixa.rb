class TrocaIdadeDosPetsPorFaixa < ActiveRecord::Migration[8.1]
  def change
    # idade agora é a faixa: filhote, adulto ou idoso (igual ao pedido de adoção)
    remove_column :pets, :idade, :integer
    add_column :pets, :idade, :string
  end
end
