class ApplicationController < ActionController::Base
  before_action :authenticate_user!
  before_action :configure_permitted_parameters, if: :devise_controller?

  # o endereço que a pessoa escolheu em "Perto de" na lista de pets (fica guardado enquanto navega)
  def adoption_escolhida
    current_user.adoptions.find_by(id: session[:adoption_id]) || current_user.adoptions.last
  end

  # cada conta é de um jeito só: quem adota não cadastra pet nem ONG, e quem cuida não pede para adotar
  def so_quem_adota
    redirect_to meus_pets_path unless current_user.adota?
  end

  def so_quem_cuida
    redirect_to pets_path unless current_user.cuida_de_pets?
  end

  def configure_permitted_parameters
    # deixa o Devise aceitar o nome no cadastro e na edição do perfil
    devise_parameter_sanitizer.permit(:sign_up, keys: [:nome])
    devise_parameter_sanitizer.permit(:account_update, keys: [:nome])
  end
end
