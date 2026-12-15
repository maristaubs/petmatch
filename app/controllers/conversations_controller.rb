# aba "Anteriores" do chat do canto da tela: a lista das conversas da pessoa e as mensagens de cada uma
class ConversationsController < ApplicationController
  before_action :so_quem_adota

  def index
    conversas = current_user.conversations.where.associated(:messages).distinct.order(updated_at: :desc).limit(20)
    render json: conversas.map { |conversa| { id: conversa.id, quando: conversa.quando, titulo: conversa.titulo } }
  end

  def show
    conversa = current_user.conversations.find(params[:id])
    render json: conversa.messages.order(:created_at).map { |mensagem| { papel: mensagem.papel, texto: mensagem.texto } }
  end
end
