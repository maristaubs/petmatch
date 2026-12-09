class MatchesController < ApplicationController
  # a confirmação do pedido é tela cheia, como as perguntas
  layout "perguntas", only: [:new, :create]

  def index
    # pedidos que eu fiz para adotar
    @meus_pedidos = current_user.matches
    # pedidos que chegaram para os meus pets
    @pedidos_recebidos = Match.joins(:pet).where(pets: { user_id: current_user.id })
    # cada parte só aparece para quem faz sentido:
    # quem cadastrou pet vê os pedidos recebidos; quem quer adotar (ou ainda não fez nada) vê os que fez
    @tenho_pets = Pet.where(user: current_user).exists?
    @quero_adotar = current_user.adoptions.any? || @meus_pedidos.any? || !@tenho_pets
  end

  def show
    @match = Match.find(params[:id])
    # só quem quer adotar e quem cuida do pet podem ver o match
    @sou_quem_cuida = @match.pet.user == current_user
    @sou_quem_adota = @match.adoption.user == current_user
    redirect_to matches_path unless @sou_quem_cuida || @sou_quem_adota
  end

  def new
    @pet = Pet.find(params[:pet_id])
    # para pedir, a pessoa precisa ter respondido as preferências (casa, criança, bichos)
    if current_user.adoptions.empty?
      redirect_to new_adoption_path
    else
      @match = Match.new(adoption: adoption_escolhida)
    end
  end

  def create
    @pet = Pet.find(params[:pet_id])
    @match = Match.new(recado: params[:match][:recado])
    @match.pet = @pet
    # o pedido de adoção tem que ser da própria pessoa
    @match.adoption = current_user.adoptions.find_by(id: params[:match][:adoption_id])
    @match.status = "pendente"
    if @match.save
      # avisa quem cuida do pet
      avisar(@pet.user, "#{current_user.nome} quer adotar #{@pet.artigo} #{@pet.nome}.")
      redirect_to match_path(@match)
    else
      render :new, status: :unprocessable_entity
    end
  end

  def update
    @match = Match.find(params[:id])
    pet = @match.pet
    if pet.user == current_user
      # quem cuida aceita ou recusa, e quem pediu fica sabendo
      @match.update(status: params[:match][:status])
      if @match.status == "aceito"
        avisar(@match.adoption.user, "#{pet.user.nome_publico} aceitou seu pedido para #{pet.artigo} #{pet.nome}. Escolha o dia da visita.")
      else
        avisar(@match.adoption.user, "#{pet.user.nome_publico} não aceitou seu pedido para #{pet.artigo} #{pet.nome} desta vez.")
      end
    elsif @match.adoption.user == current_user
      # quem quer adotar escolhe o dia da visita, e quem cuida fica sabendo
      @match.update(data_visita: params[:match][:data_visita])
      avisar(pet.user, "#{current_user.nome} marcou a visita para #{pet.artigo} #{pet.nome}: #{@match.data_visita.strftime("%d/%m às %Hh")}.")
    end
    redirect_to match_path(@match)
  end

  private

  def avisar(user, texto)
    notification = Notification.new(texto: texto)
    notification.user = user
    notification.match = @match
    notification.save
  end
end
