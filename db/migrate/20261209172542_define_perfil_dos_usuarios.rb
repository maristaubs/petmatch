class DefinePerfilDosUsuarios < ActiveRecord::Migration[8.1]
  # perfil: "adotar" (quem quer adotar) ou "cuidar" (ONG ou pessoa que doa pets)
  def up
    add_column :users, :perfil, :string, default: "adotar", null: false

    # quem já tem pet cadastrado, ou tem ONG e nunca pediu para adotar, cuida de pets
    User.reset_column_information
    User.find_each do |user|
      cuida = user.pets.any? || (user.organization.present? && user.adoptions.empty?)
      user.update_column(:perfil, "cuidar") if cuida
    end
  end

  def down
    remove_column :users, :perfil
  end
end
