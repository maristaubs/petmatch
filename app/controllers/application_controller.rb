class ApplicationController < ActionController::Base
  before_action :authenticate_user!
  before_action :configure_permitted_parameters, if: :devise_controller?

  # o endereço que a pessoa escolheu em "Perto de" na lista de pets (fica guardado enquanto navega)
  def adoption_escolhida
    current_user.adoptions.find_by(id: session[:adoption_id]) || current_user.adoptions.last
  end

  def configure_permitted_parameters
    # deixa o Devise aceitar o nome no cadastro e na edição do perfil
    devise_parameter_sanitizer.permit(:sign_up, keys: [:nome])
    devise_parameter_sanitizer.permit(:account_update, keys: [:nome])
  end
end
