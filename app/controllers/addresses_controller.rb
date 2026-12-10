class AddressesController < ApplicationController
  layout "perguntas"

  def new
    # cada pessoa tem um endereço só: quem já tem, muda o que tem
    if current_user.addresses.any?
      redirect_to params[:para] == "pet" ? new_pet_path : edit_address_path(current_user.endereco)
    else
      @address = Address.new
    end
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

  # mudar de endereço, pelas configurações ou pelo "Perto de" da lista de pets
  def edit
    @address = current_user.addresses.find(params[:id])
  end

  def update
    @address = current_user.addresses.find(params[:id])
    if @address.update(address_params)
      aviso = "Não achamos esse endereço no mapa: a distância até os pets não vai funcionar." unless @address.geocoded?
      if current_user.adota? && current_user.casa
        # a lista é refeita com o endereço novo e a pessoa fica sabendo por quê
        redirect_to pets_path, notice: "Endereço trocado. A lista agora mostra os pets que combinam perto de #{@address.rua}, #{@address.numero}.", alert: aviso
      else
        redirect_to configuracoes_path(anchor: "enderecos"), notice: "Endereço trocado.", alert: aviso
      end
    else
      render :edit, status: :unprocessable_entity
    end
  end

  private

  def address_params
    params.require(:address).permit(:rua, :numero, :cidade, :cep)
  end
end
