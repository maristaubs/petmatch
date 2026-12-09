class Users::RegistrationsController < Devise::RegistrationsController
  # criar conta é tela cheia, uma pergunta por vez
  layout "perguntas", only: [:new, :create]

  # quem escolheu "tenho pet para doar" fica com o perfil de quem cuida
  def create
    super do |user|
      user.update(perfil: "cuidar") if user.persisted? && params[:quem] == "doar"
    end
  end

  protected

  # depois de mudar e-mail ou senha, volta para as configurações
  def after_update_path_for(resource)
    configuracoes_path
  end

  # depois de criar a conta: quem quer adotar conta como é a casa e a rotina;
  # ONG conta sobre ela; quem cuida por conta própria vai para o endereço do pet
  def after_sign_up_path_for(resource)
    if params[:quem] == "doar" && params[:ong] == "sim"
      new_organization_path
    elsif params[:quem] == "doar"
      new_address_path(para: "pet")
    else
      new_adoption_path
    end
  end
end
