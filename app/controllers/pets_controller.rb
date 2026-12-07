class PetsController < ApplicationController
  skip_before_action :authenticate_user!, only: [:index, :show]

  def index
    @pets = Pet.where(status: "disponível")

    # se a pessoa já tem um pedido de adoção, mostra só os pets que combinam
    @adoption = current_user.adoptions.last if user_signed_in?
    if @adoption
      @pets = @pets.where(especie: @adoption.especie_procurada) unless @adoption.especie_procurada == "tanto faz"
      @pets = @pets.where(porte: @adoption.porte_procurado)
    end
  end

  def show
    @pet = Pet.find(params[:id])
    @match = Match.new
  end

  def new
    @pet = Pet.new
  end

  def create
    @pet = Pet.new(pet_params)
    @pet.user = current_user
    @pet.status = "disponível"
    if @pet.save
      redirect_to pet_path(@pet)
    else
      render :new, status: :unprocessable_entity
    end
  end

  private

  def pet_params
    params.require(:pet).permit(:nome, :especie, :porte, :idade, :sexo, :personalidade,
                                :vacinado, :castrado, :vermifugado,
                                :convive_com_criancas, :convive_com_cachorros, :convive_com_gatos, :se_adapta_a_ape)
  end
end
