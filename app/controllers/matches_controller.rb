class MatchesController < ApplicationController
  # a confirmação do pedido é tela cheia, como as perguntas
  layout "perguntas", only: [:new, :create]

  def index
    # pedidos que eu fiz para adotar
    @meus_pedidos = current_user.matches.order(created_at: :desc)
  end

  def recebidos
    # pedidos que chegaram para os meus pets
    @pedidos_recebidos = Match.joins(:pet).where(pets: { user_id: current_user.id }).order(created_at: :desc)
  end

  def show
    @match = Match.find(params[:id])
    # só quem quer adotar e quem cuida do pet podem ver o match
    @sou_quem_cuida = @match.pet.user == current_user
    @sou_quem_adota = @match.adoption.user == current_user
    redirect_to matches_path unless @sou_quem_cuida || @sou_quem_adota
  end

  # pedir para adotar é só de quem adota
  before_action :so_quem_adota, only: [:new, :create]

  def new
    @pet = Pet.find(params[:pet_id])
    # já pediu este pet: mostra o pedido em vez de pedir de novo
    pedido = current_user.matches.find_by(pet: @pet)
    if pedido
      redirect_to match_path(pedido)
    # já foi adotado: a página do pet explica
    elsif @pet.status == "adotado"
      redirect_to pet_path(@pet)
    # para pedir, a pessoa precisa ter respondido as preferências (casa, criança, bichos)
    elsif current_user.adoptions.empty?
      redirect_to new_adoption_path
    # já tem 3 esperando resposta: volta para o pet, que explica o limite
    elsif current_user.no_limite_de_solicitacoes?
      redirect_to pet_path(@pet)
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
    if @pet.status == "adotado"
      redirect_to pet_path(@pet)
    elsif @match.save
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
      # quem cuida aceita, recusa ou marca como adotado, e quem pediu fica sabendo
      @match.update(status: params[:match][:status])
      if @match.status == "adotado"
        pet.marcar_como_adotado(@match)
        # Sua casa: a casa para onde o pet foi passa a ter esse bicho
        if pet.especie == "cachorro"
          @match.adoption.update(tem_cachorros: true)
        else
          @match.adoption.update(tem_gatos: true)
        end
        avisar(@match.adoption.user, "#{pet.nome} é #{pet.sexo == "fêmea" ? "sua" : "seu"}! #{pet.user.nome_publico} confirmou a adoção.")
      elsif @match.status == "aceito"
        avisar(@match.adoption.user, "#{pet.user.nome_publico} aceitou sua solicitação de adoção d#{pet.artigo} #{pet.nome}. Escolha o dia da visita.")
      else
        avisar(@match.adoption.user, "#{pet.user.nome_publico} não aceitou sua solicitação de adoção d#{pet.artigo} #{pet.nome} desta vez.")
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
