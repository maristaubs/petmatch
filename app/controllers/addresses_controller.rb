class AddressesController < ApplicationController
  layout "perguntas"

  def new
    @address = Address.new
  end

  def create
    @address = Address.new(address_params)
    @address.user = current_user
    if @address.save
      # volta para onde a pessoa estava indo: cadastrar pet ou pedido de adoção
      if params[:para] == "pet"
        redirect_to new_pet_path
      else
        redirect_to new_adoption_path
      end
    else
      render :new, status: :unprocessable_entity
    end
  end

  private

  def address_params
    params.require(:address).permit(:rua, :numero, :cidade, :cep)
  end
end
