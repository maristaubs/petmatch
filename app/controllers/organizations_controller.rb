class OrganizationsController < ApplicationController
  layout "perguntas"
  # ONG é só de quem cuida de pets
  before_action :so_quem_cuida

  def new
    @organization = Organization.new
  end

  # o nome da ONG é o nome da conta, que ela já deu ao criar a conta
  def create
    @organization = Organization.new(organization_params)
    @organization.nome = current_user.nome
    @organization.user = current_user
    if @organization.save
      redirect_to new_pet_path
    else
      render :new, status: :unprocessable_entity
    end
  end

  private

  def organization_params
    params.require(:organization).permit(:sobre)
  end
end
