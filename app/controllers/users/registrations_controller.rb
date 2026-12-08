class Users::RegistrationsController < Devise::RegistrationsController
  # criar conta é tela cheia, uma pergunta por vez
  layout "perguntas", only: [:new, :create]

  protected

  # depois de criar a conta: quem quer adotar conta como é a casa e a rotina,
  # quem tem pet para doar diz se é de uma ONG
  def after_sign_up_path_for(resource)
    if params[:quem] == "doar"
      new_organization_path
    else
      new_adoption_path
    end
  end
end
