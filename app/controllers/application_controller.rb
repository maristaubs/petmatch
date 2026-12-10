class ApplicationController < ActionController::Base
  before_action :authenticate_user!
  before_action :configure_permitted_parameters, if: :devise_controller?
  before_action :perguntar_como_foi_a_visita, if: -> { user_signed_in? && current_user.cuida_de_pets? }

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

  # no dia seguinte à visita, quem cuida recebe o aviso para contar como foi.
  # é criado aqui, quando a pessoa abre o app, para não precisar de tarefa agendada no servidor
  def perguntar_como_foi_a_visita
    visitas = Match.joins(:pet).where(pets: { user_id: current_user.id }, status: "aceito", perguntou_visita: false)
                   .where("data_visita < ?", Time.current.beginning_of_day)
    visitas.each do |match|
      pet = match.pet
      Notification.create(user: current_user, match: match,
                          texto: "Como foi a visita de #{match.adoption.user.nome} com #{pet.artigo} #{pet.nome}? Conte se #{pet.sexo == "fêmea" ? "ela" : "ele"} vai ser adotad#{pet.artigo}.")
      match.update(perguntou_visita: true)
    end
  end

  def configure_permitted_parameters
    # deixa o Devise aceitar o nome no cadastro e na edição do perfil
    devise_parameter_sanitizer.permit(:sign_up, keys: [:nome])
    devise_parameter_sanitizer.permit(:account_update, keys: [:nome])
  end
end
