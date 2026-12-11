class MatchesController < ApplicationController
  # a confirmação do pedido é tela cheia, como as perguntas
  layout "perguntas", only: [:new, :create]

  def index
    # pedidos que eu fiz para adotar
    # as que a própria pessoa cancelou somem da lista dela
    @meus_pedidos = current_user.matches.where.not(status: "cancelado").order(created_at: :desc)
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
    pedido = current_user.matches.where.not(status: "cancelado").find_by(pet: @pet)
    if pedido
      redirect_to match_path(pedido)
    # adotado, com visita marcada ou pausado: a página do pet explica
    elsif @pet.status != "disponível"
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
    if @pet.status != "disponível"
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
    if @match.pet.user == current_user
      responder_como_quem_cuida
    elsif @match.adoption.user == current_user
      marcar_visita
    end
    redirect_to match_path(@match)
  end

  # "Cancelar" no card de "Minhas solicitações": só quem pediu, e só antes da adoção ser decidida
  def cancelar
    @match = Match.find(params[:id])
    pet = @match.pet
    if @match.adoption.user == current_user && ["pendente", "aceito"].include?(@match.status)
      tinha_visita = @match.data_visita.present?
      @match.update(status: "cancelado", data_visita: nil)
      # se a visita estava marcada, o pet volta para a lista
      pet.voltar_para_a_lista if tinha_visita
      avisar(pet.user, "#{current_user.nome} cancelou a solicitação para adotar #{pet.artigo} #{pet.nome}.")
      flash[:notice] = "Solicitação para adotar #{pet.artigo} #{pet.nome} cancelada."
    end
    redirect_to matches_path
  end

  private

  # quem cuida aprova ou não; depois da visita, conta se o pet foi adotado.
  # quem pediu sempre fica sabendo pelo sininho
  def responder_como_quem_cuida
    pet = @match.pet
    quem_pediu = @match.adoption.user
    novo_status = params[:match][:status]
    motivo = params[:match][:motivo].presence

    if params[:match][:visita] == "não aconteceu"
      # a visita é desmarcada: o pet volta para a lista e quem pediu escolhe outro dia
      @match.update(data_visita: nil, perguntou_visita: false)
      pet.voltar_para_a_lista
      avisar(quem_pediu, "A visita para #{pet.artigo} #{pet.nome} não aconteceu. Escolha outro dia.")
    elsif novo_status == "aceito"
      @match.update(status: "aceito", respondido_em: Time.current)
      avisar(quem_pediu, "#{pet.user.nome_publico} aprovou sua solicitação de adoção d#{pet.artigo} #{pet.nome}. Escolha o dia da visita.")
    elsif novo_status == "recusado"
      @match.update(status: "recusado", motivo: motivo, respondido_em: Time.current)
      avisar(quem_pediu, "Sua solicitação de adoção d#{pet.artigo} #{pet.nome} não foi aprovada.")
    elsif novo_status == "adotado"
      @match.update(status: "adotado")
      pet.marcar_como_adotado(@match)
      # Sua casa: a casa para onde o pet foi passa a ter esse bicho
      if pet.especie == "cachorro"
        @match.adoption.update(tem_cachorros: true)
      else
        @match.adoption.update(tem_gatos: true)
      end
      avisar(quem_pediu, "#{pet.nome} é #{pet.sexo == "fêmea" ? "sua" : "seu"}! #{pet.user.nome_publico} confirmou a adoção.")
    elsif novo_status == "não confirmado"
      @match.update(status: "não confirmado", motivo: motivo)
      pet.voltar_para_a_lista
      avisar(quem_pediu, "A adoção d#{pet.artigo} #{pet.nome} não foi confirmada depois da visita.")
    end
  end

  # quem pediu escolhe o dia da visita (só depois de aprovada, a partir de amanhã); o pet sai da lista até lá
  def marcar_visita
    return unless @match.status == "aceito" && params[:match][:data_visita].present?
    return if Time.zone.parse(params[:match][:data_visita]) < Date.tomorrow.beginning_of_day

    pet = @match.pet
    @match.update(data_visita: params[:match][:data_visita], perguntou_visita: false)
    pet.update(status: "visita marcada")
    avisar(pet.user, "#{current_user.nome} marcou a visita para #{pet.artigo} #{pet.nome}: #{@match.data_visita.strftime("%d/%m às %Hh")}.")
  end

  def avisar(user, texto)
    notification = Notification.new(texto: texto)
    notification.user = user
    notification.match = @match
    notification.save
  end
end
