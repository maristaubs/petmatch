class ApplicationController < ActionController::Base
  # TESTE: escolher o rodapé (?rodape=r1, r2 ou r3); fica guardado enquanto navega
  before_action { session[:rodape] = params[:rodape] if %w[r1 r2 r3].include?(params[:rodape]) }
  before_action :authenticate_user!
  before_action :configure_permitted_parameters, if: :devise_controller?

  def configure_permitted_parameters
    # deixa o Devise aceitar o nome no cadastro e na edição do perfil
    devise_parameter_sanitizer.permit(:sign_up, keys: [:nome])
    devise_parameter_sanitizer.permit(:account_update, keys: [:nome])
  end
end
