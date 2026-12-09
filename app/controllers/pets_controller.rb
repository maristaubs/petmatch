class PetsController < ApplicationController
  skip_before_action :authenticate_user!, only: [:index, :show]

  def index
    @pets = Pet.where(status: "disponível")

    # se a pessoa já tem um pedido de adoção, mostra só os pets que combinam
    # (?todos=true mostra todos, sem filtro)
    if user_signed_in? && params[:todos].blank?
      session[:adoption_id] = params[:adoption_id] if params[:adoption_id]
      @adoption = adoption_escolhida
    end
    if @adoption
      @pets = @adoption.pets_que_combinam
      # nenhum pet combina: sugere mudar uma preferência só
      @sugestoes = @adoption.sugestoes if @pets.empty?
    end

    @total_pets = @pets.count

    # 12 pets por página
    @pagina = params[:pagina].to_i
    @pagina = 1 if @pagina < 1
    @total_paginas = (@pets.count / 12.0).ceil
    @pagina = @total_paginas if @pagina > @total_paginas && @total_paginas > 0
    @pets = @pets.order(:id).limit(12).offset((@pagina - 1) * 12)
  end

  # painel de filtros: quantos pets aparecem com as opções marcadas (sem salvar nada)
  def contagem
    adoption = current_user.adoptions.find(params[:adoption_id]).dup
    adoption.assign_attributes(params.require(:adoption).permit(:distancia_maxima, especies: [], portes: [], idades: []))
    adoption.limpar_listas
    render plain: adoption.pets_que_combinam.count
  end

  def show
    @pet = Pet.find(params[:id])
    @match = Match.new
    @adoption = adoption_escolhida if user_signed_in?
  end

  def new
    # o pet fica no endereço de quem cuida: sem endereço, cadastra primeiro
    if current_user.addresses.empty?
      redirect_to new_address_path(para: "pet")
    # e precisa dizer quando recebe visita
    elsif current_user.dias_visita.empty?
      redirect_to horarios_path(para: "pet")
    else
      @pet = Pet.new
    end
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

  def meus
    @pets = current_user.pets.order(created_at: :desc)
  end

  def edit
    @pet = current_user.pets.find(params[:id])
  end

  def update
    @pet = current_user.pets.find(params[:id])
    if @pet.update(pet_params)
      redirect_to meus_pets_path
    else
      render :edit, status: :unprocessable_entity
    end
  end

  private

  def pet_params
    params.require(:pet).permit(:status, :nome, :especie, :porte, :idade, :sexo, :personalidade,
                                :vacinado, :castrado, :vermifugado,
                                :convive_com_criancas, :convive_com_cachorros, :convive_com_gatos, :se_adapta_a_ape, photos: [])
  end
end
