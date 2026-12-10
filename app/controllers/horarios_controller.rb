class HorariosController < ApplicationController
  layout "perguntas"

  def edit
    @user = current_user
  end

  def update
    @user = current_user
    @user.assign_attributes(horarios_params)
    # chave "mesmo horário" desligada: os dias e as horas vêm da lista, um dia por linha
    @user.assign_attributes(horarios_da_lista) unless @user.mesmo_horario

    if @user.save
      # quem veio do cadastro de pet volta para ele
      redirect_to params[:para] == "pet" ? new_pet_path : pets_path
    else
      render :edit, status: :unprocessable_entity
    end
  end

  private

  def horarios_params
    # sem nenhum dia marcado o navegador não manda dias_visita: vira lista vazia, senão ficavam os dias antigos
    params.require(:user)
          .permit(:mesmo_horario, :visita_das, :visita_ate, dias_visita: [])
          .with_defaults(dias_visita: [])
  end

  # por_dia: { "sábado" => { ligado: "1", das: "9", ate: "12" }, ... }
  def horarios_da_lista
    por_dia = params.fetch(:por_dia, {}).permit(User::DIAS_DA_SEMANA.map { |dia| { dia => [:ligado, :das, :ate] } })
    dias = User::DIAS_DA_SEMANA.select { |dia| por_dia.dig(dia, :ligado) == "1" }
    horas = dias.to_h { |dia| [dia, [por_dia[dia][:das].to_i, por_dia[dia][:ate].to_i]] }
    { dias_visita: dias, horas_por_dia: horas }
  end
end
