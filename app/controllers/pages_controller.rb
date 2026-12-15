class PagesController < ApplicationController
  skip_before_action :authenticate_user!, only: [ :home, :perguntas ]

  # a home é para quem ainda não entrou: quem adota vai para os pets;
  # quem cuida vai para os seus pets ou, se ainda não tem nenhum, para o cadastro do pet
  def home
    return unless user_signed_in?

    if current_user.adota?
      redirect_to pets_path
    elsif current_user.pets.any?
      redirect_to meus_pets_path
    else
      redirect_to new_pet_path
    end
  end

  def perguntas
    @grupos = YAML.load_file(Rails.root.join("config/perguntas_frequentes.yml"))
  end
end
