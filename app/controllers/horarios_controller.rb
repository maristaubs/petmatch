class HorariosController < ApplicationController
  layout "perguntas"

  def edit
    @user = current_user
  end

  def update
    @user = current_user
    if @user.update(horarios_params)
      # quem veio do cadastro de pet volta para ele
      redirect_to params[:para] == "pet" ? new_pet_path : pets_path
    else
      render :edit, status: :unprocessable_entity
    end
  end

  private

  def horarios_params
    # sem nenhum dia marcado o navegador não manda dias_visita: vira lista vazia, senão ficavam os dias antigos
    params.require(:user).permit(:visita_das, :visita_ate, dias_visita: []).with_defaults(dias_visita: [])
  end
end
