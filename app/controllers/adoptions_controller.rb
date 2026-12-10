class AdoptionsController < ApplicationController
  # as preferências do pedido novo são tela cheia, uma pergunta por vez
  layout "perguntas", only: [:new, :create]
  # contar a casa e pedir para adotar é só de quem adota
  before_action :so_quem_adota, only: [:new, :create]

  # "O que eu procuro" não existe mais: a casa fica nas configurações
  def index
    redirect_to configuracoes_path(anchor: "casa")
  end

  def new
    # o pedido precisa de uma casa: se a pessoa ainda não tem endereço, cadastra primeiro
    if current_user.addresses.empty?
      redirect_to new_address_path
    # quem já respondeu as preferências vai direto para os pets que combinam
    # ("Quero adotar" e "Achar meu pet" não pedem tudo de novo). ?nova=1 é para uma casa nova
    elsif current_user.adoptions.any? && params[:nova].blank?
      redirect_to pets_path
    else
      @adoption = Adoption.new
    end
  end

  def create
    @adoption = Adoption.new(adoption_params)
    @adoption.user = current_user
    # porte só vale para cachorro, e em apartamento não tem cachorro grande
    @adoption.limpar_listas
    @adoption.portes = [] if @adoption.especies == ["gato"]
    @adoption.portes -= ["grande"] if @adoption.tipo_moradia == "apartamento"
    if @adoption.save
      redirect_to pets_path
    else
      render :new, status: :unprocessable_entity
    end
  end

  def edit
    @adoption = current_user.adoptions.find(params[:id])
  end

  def update
    @adoption = current_user.adoptions.find(params[:id])
    if @adoption.update(adoption_params)
      # veio de uma sugestão da lista vazia: volta para a lista, já com os pets
      if params[:voltar_para_pets]
        redirect_to pets_path(adoption_id: @adoption.id)
      else
        redirect_to configuracoes_path(anchor: "casa")
      end
    else
      render :edit, status: :unprocessable_entity
    end
  end

  def outro_endereco
    atual = current_user.adoptions.find(params[:id])
    address = Address.new(params.require(:address).permit(:cep, :rua, :numero, :cidade))
    address.user = current_user
    if address.save
      # o endereço novo começa com os mesmos filtros e respostas do atual; só muda o lugar
      nova = atual.dup
      nova.address = address
      nova.tipo_moradia = params[:tipo_moradia] if params[:tipo_moradia].present?
      nova.portes -= ["grande"] if nova.tipo_moradia == "apartamento"
      nova.save!
      session[:adoption_id] = nova.id
      aviso = "Não achamos esse endereço no mapa: a distância não vai funcionar." unless address.geocoded?
      redirect_to pets_path(adoption_id: nova.id), alert: aviso
    else
      redirect_to pets_path(adoption_id: atual.id), alert: "Faltou a rua, o número ou a cidade."
    end
  end

  private

  def adoption_params
    params.require(:adoption).permit(:address_id, :tipo_moradia, :tem_criancas, :tem_cachorros, :tem_gatos,
                                     :distancia_maxima, especies: [], portes: [], idades: [])
  end
end
