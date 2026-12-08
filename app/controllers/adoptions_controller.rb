class AdoptionsController < ApplicationController
  # as preferências do pedido novo são tela cheia, uma pergunta por vez
  layout "perguntas", only: [:new, :create]

  def index
    @adoptions = current_user.adoptions
  end

  def new
    # o pedido precisa de uma casa: se a pessoa ainda não tem endereço, cadastra primeiro
    if current_user.addresses.empty?
      redirect_to new_address_path
    else
      @adoption = Adoption.new
    end
  end

  def create
    @adoption = Adoption.new(adoption_params)
    @adoption.user = current_user
    # porte só vale para cachorro, e em apartamento não tem cachorro grande
    @adoption.porte_procurado = "tanto faz" if @adoption.especie_procurada == "gato"
    @adoption.porte_procurado = "tanto faz" if @adoption.tipo_moradia == "apartamento" && @adoption.porte_procurado == "grande"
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
        redirect_to pets_path(adoption_id: @adoption.id, jeito: params[:jeito])
      else
        redirect_to adoptions_path
      end
    else
      render :edit, status: :unprocessable_entity
    end
  end

  private

  def adoption_params
    params.require(:adoption).permit(:address_id, :especie_procurada, :porte_procurado, :idade_procurada,
                                     :tipo_moradia, :tem_criancas, :tem_cachorros, :tem_gatos, :distancia_maxima)
  end
end
