class PetsController < ApplicationController
  skip_before_action :authenticate_user!, only: [:index, :show]

  def index
    @pets = Pet.where(status: "disponível")

    # se a pessoa já tem um pedido de adoção, mostra só os pets que combinam
    if user_signed_in?
      @adoption = params[:adoption_id] ? current_user.adoptions.find(params[:adoption_id]) : current_user.adoptions.last
    end
    if @adoption
      @pets = @pets.where(especie: @adoption.especie_procurada) unless @adoption.especie_procurada == "tanto faz"
      # porte só vale para cachorro: os gatos aparecem de todos os tamanhos
      unless @adoption.porte_procurado == "tanto faz"
        @pets = @pets.where(porte: @adoption.porte_procurado).or(@pets.where(especie: "gato"))
      end
      @pets = @pets.where(idade: @adoption.idade_procurada) unless @adoption.idade_procurada == "tanto faz"

      # cachorro grande não aparece para quem mora em apartamento
      @pets = @pets.where.not(especie: "cachorro", porte: "grande") if @adoption.tipo_moradia == "apartamento"

      # só os pets de quem mora dentro da distância que a pessoa escolheu
      casa = @adoption.address
      if casa.geocoded?
        perto = Address.near([casa.latitude, casa.longitude], @adoption.distancia_maxima || 10)
        @pets = @pets.where(user_id: perto.map(&:user_id))
      end
    end

    # 12 pets por página
    @pagina = params[:pagina].to_i
    @pagina = 1 if @pagina < 1
    @total_paginas = (@pets.count / 12.0).ceil
    @pagina = @total_paginas if @pagina > @total_paginas && @total_paginas > 0
    @pets = @pets.order(:id).limit(12).offset((@pagina - 1) * 12)
  end

  def show
    @pet = Pet.find(params[:id])
    @match = Match.new
    @adoption = current_user.adoptions.last if user_signed_in?
  end

  def new
    # o pet fica no endereço de quem cuida: sem endereço, cadastra primeiro
    if current_user.addresses.empty?
      redirect_to new_address_path(para: "pet")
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

  private

  def pet_params
    params.require(:pet).permit(:nome, :especie, :porte, :idade, :sexo, :personalidade,
                                :vacinado, :castrado, :vermifugado,
                                :convive_com_criancas, :convive_com_cachorros, :convive_com_gatos, :se_adapta_a_ape, photos: [])
  end
end
