Rails.application.routes.draw do
  devise_for :users, controllers: { registrations: "users/registrations" }
  root to: "pages#home"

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
  resources :matches, only: [:index, :show, :update]
  # pedidos que chegaram para os pets de quem cuida ("Meus pedidos" é só de quem adota)
  get "pedidos_recebidos", to: "matches#recebidos", as: :pedidos_recebidos
  # a foto no topo leva para cá: dados, endereços, casa, horários, ONG
  get "configuracoes", to: "configuracoes#show", as: :configuracoes
  patch "configuracoes", to: "configuracoes#update"
  resources :adoptions, only: [:index, :new, :create, :edit, :update]
  resources :addresses, only: [:new, :create]
  # "+ Outro endereço" na lista de pets: cria o endereço e copia os filtros do endereço atual
  post "adoptions/:id/outro_endereco", to: "adoptions#outro_endereco", as: :outro_endereco
  resources :organizations, only: [:new, :create]

  # Reveal health status on /up that returns 200 if the app boots with no exceptions, otherwise 500.
  get "up" => "rails/health#show", as: :rails_health_check
end
