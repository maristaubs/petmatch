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
    params.require(:user).permit(:visita_das, :visita_ate, dias_visita: [])
  end
end
