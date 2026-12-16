class PetsController < ApplicationController
  skip_before_action :authenticate_user!, only: [:index, :show]

  def index
    @pets = Pet.where(status: "disponível")

    # se a pessoa já tem um pedido de adoção, mostra só os pets que combinam
    # (?todos=true mostra todos, sem filtro)
    if user_signed_in? && params[:todos].blank?
      @adoption = adoption_escolhida
    end
    @pets_que_combinam_menos = []
    if @adoption
      @pets = @adoption.pets_que_combinam.to_a
      # nenhum pet combina: sugere mudar uma preferência só
      @sugestoes = @adoption.sugestoes if @pets.empty?
      # do que mais combina para o que menos combina; abaixo de 60% fica no "Ver mais", no fim da lista
      porcentagens = @pets.to_h { |pet| [pet, @adoption.compatibilidade(pet)] }
      @pets = @pets.sort_by { |pet| [-porcentagens[pet], pet.id] }
      @pets_que_combinam_menos = @pets.select { |pet| porcentagens[pet] < 60 }
      @pets -= @pets_que_combinam_menos
    else
      @pets = @pets.order(:id).to_a
    end

    @total_pets = @pets.size + @pets_que_combinam_menos.size

    # 12 pets por página
    @pagina = params[:pagina].to_i
    @pagina = 1 if @pagina < 1
    @total_paginas = (@pets.size / 12.0).ceil
    @pagina = @total_paginas if @pagina > @total_paginas && @total_paginas > 0
    @pets = @pets[(@pagina - 1) * 12, 12] || []
    # o "Ver mais" só aparece na última página
    @pets_que_combinam_menos = [] if @pagina < @total_paginas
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

  # cadastrar pet é só de quem cuida
  before_action :so_quem_cuida, only: [:new, :create]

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
    guardar_recortes(@pet.photos.to_a)
    if @pet.save
      redirect_to pet_path(@pet)
    else
      render :new, status: :unprocessable_entity
    end
  end

  def meus
    pets = current_user.pets.order(created_at: :desc)
    # primeiro os pets que esperam alguma coisa de quem cuida
    esperando, outros = pets.partition { |pet| pet.esperando_quem_cuida? }
    @pets = esperando + outros
  end

  def edit
    @pet = current_user.pets.find(params[:id])
  end

  def update
    @pet = current_user.pets.find(params[:id])
    # fotos novas entram junto com as que já tinha (sem apagar as antigas)
    novas = params[:pet][:photos].to_a.compact_blank
    @pet.photos.attach(novas) if novas.any?
    # fotos que a pessoa tirou no formulário
    @pet.photos.where(id: params[:remover_fotos]).each do |foto|
      @pet.recortes.delete(foto.key)
      foto.purge_later
    end
    guardar_recortes(novas.any? ? @pet.photos.order(:id).last(novas.size) : [])
    if @pet.update(pet_params.except(:photos))
      # "Marcar como adotado" em Meus pets, sem solicitação aceita: encerra as que estavam abertas
      @pet.marcar_como_adotado if pet_params[:status] == "adotado"
      redirect_to meus_pets_path
    else
      render :edit, status: :unprocessable_entity
    end
  end

  private

  # enquadramento de cada foto (arrastar e zoom), guardado pela chave da foto no Cloudinary.
  # fotos_novas vêm na mesma ordem dos recortes_novos do formulário
  def guardar_recortes(fotos_novas)
    params[:recortes_novos].to_a.each_with_index do |recorte, i|
      foto = fotos_novas[i]
      @pet.recortes[foto.key] = recorte if foto && recorte_valido?(recorte)
    end
    params[:recortes]&.each do |key, recorte|
      @pet.recortes[key] = recorte if recorte_valido?(recorte)
    end
  end

  # x, y, largura e altura em fração da foto: "0.12,0.3,0.5,0.4"
  def recorte_valido?(recorte)
    recorte.to_s.match?(/\A[\d.]+,[\d.]+,[\d.]+,[\d.]+\z/)
  end

  def pet_params
    params.require(:pet).permit(:status, :nome, :especie, :porte, :idade, :sexo, :personalidade,
                                :vacinado, :castrado, :vermifugado,
                                :convive_com_criancas, :convive_com_cachorros, :convive_com_gatos, :se_adapta_a_ape,
                                :fica_sozinho, :energia, photos: [])
  end
end
