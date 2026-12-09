class ConfiguracoesController < ApplicationController
  def show
    @user = current_user
  end

  # nome e foto (e-mail e senha ficam na tela do Devise)
  def update
    @user = current_user
    if @user.update(configuracoes_params)
      redirect_to configuracoes_path, notice: "Dados salvos."
    else
      render :show, status: :unprocessable_entity
    end
  end

  private

  def configuracoes_params
    params.require(:user).permit(:nome, :photo)
  end
end
