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
    # ("Quero adotar" e "Achar meu pet" não pedem tudo de novo)
    elsif current_user.adoptions.any?
      redirect_to pets_path
    else
      @adoption = Adoption.new
    end
  end

  def create
    @adoption = Adoption.new(adoption_params)
    @adoption.user = current_user
    @adoption.address = current_user.endereco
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
        redirect_to pets_path
      else
        redirect_to configuracoes_path(anchor: "casa")
      end
    else
      render :edit, status: :unprocessable_entity
    end
  end

  private

  def adoption_params
    params.require(:adoption).permit(:tipo_moradia, :tem_criancas, :tem_cachorros, :tem_gatos,
                                     :distancia_maxima, especies: [], portes: [], idades: [])
  end
end
