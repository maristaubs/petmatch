class AddCompatibilidadeToAdoptionsAndPets < ActiveRecord::Migration[8.1]
  def change
    add_column :adoptions, :horas_fora, :integer
    add_column :adoptions, :companhias, :string, array: true, default: [], null: false
    add_column :pets, :fica_sozinho, :string
    add_column :pets, :energia, :string
  end
end
