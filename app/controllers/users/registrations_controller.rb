class Users::RegistrationsController < Devise::RegistrationsController
  # criar conta é tela cheia, uma pergunta por vez
  layout "perguntas", only: [:new, :create]

  protected

  # depois de criar a conta, a pessoa já vai contar como é a casa e a rotina
  def after_sign_up_path_for(resource)
    new_adoption_path
  end
end
