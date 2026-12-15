Rails.application.routes.draw do
  devise_for :users, controllers: { registrations: "users/registrations" }
  root to: "pages#home"
  get "perguntas-frequentes", to: "pages#perguntas", as: :perguntas_frequentes
  # chat do canto da tela: recebe a pergunta e devolve a resposta da IA
  post "assistente", to: "assistente#responder", as: :assistente
  # aba "Anteriores" do chat: a lista das conversas e cada conversa, em JSON
  resources :conversations, only: [:index, :show]

  get "pets/contagem", to: "pets#contagem", as: :contagem_pets
  # pets de quem cuida: editar, pausar
  get "meus_pets", to: "pets#meus", as: :meus_pets
  resources :pets, only: [:index, :show, :new, :create, :edit, :update] do
    # "quero adotar": cria o match com status pendente
    resources :matches, only: [:new, :create]
    # coração: salva o pet para ver depois
    resources :favorites, only: [:create]
  end
  resources :favorites, only: [:index, :destroy]
  # sininho: avisos de pedido recebido, aceito, recusado e visita marcada
  resources :notifications, only: [:index, :update] do
    # "Marcar todas como lidas", no topo do popup do sininho
    patch :ler_todas, on: :collection
  end
  # dias e horários em que quem cuida recebe visita
  get "horarios", to: "horarios#edit", as: :horarios
  patch "horarios", to: "horarios#update"
  resources :matches, only: [:index, :show, :update] do
    # quem pediu desiste da solicitação
    patch :cancelar, on: :member
  end
  # pedidos que chegaram para os pets de quem cuida (os de quem adota ficam em "Minhas solicitações")
  get "pedidos_recebidos", to: "matches#recebidos", as: :pedidos_recebidos
  # a foto no topo leva para cá: dados, endereços, casa, horários, ONG
  get "configuracoes", to: "configuracoes#show", as: :configuracoes
  patch "configuracoes", to: "configuracoes#update"
  resources :adoptions, only: [:new, :create, :edit, :update]
  # cada pessoa tem um endereço só: cadastra uma vez e depois muda nas configurações
  resources :addresses, only: [:new, :create, :edit, :update]
  resources :organizations, only: [:new, :create]

  # Reveal health status on /up that returns 200 if the app boots with no exceptions, otherwise 500.
  get "up" => "rails/health#show", as: :rails_health_check
end
