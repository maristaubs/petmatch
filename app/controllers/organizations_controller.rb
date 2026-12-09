class OrganizationsController < ApplicationController
  layout "perguntas"
  # ONG é só de quem cuida de pets
  before_action :so_quem_cuida

  def new
    @organization = Organization.new
  end

  def create
    @organization = Organization.new(organization_params)
    @organization.user = current_user
    if @organization.save
      redirect_to new_pet_path
    else
      render :new, status: :unprocessable_entity
    end
  end

  private

  def organization_params
    params.require(:organization).permit(:nome, :sobre)
  end
end
