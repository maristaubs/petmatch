Rails.application.routes.draw do
  devise_for :users, controllers: { registrations: "users/registrations" }
  root to: "pages#home"

  get "pets/contagem", to: "pets#contagem", as: :contagem_pets
  resources :pets, only: [:index, :show, :new, :create] do
    # "quero adotar": cria o match com status pendente
    resources :matches, only: [:new, :create]
  end
  resources :matches, only: [:index, :show, :update]
  resources :adoptions, only: [:index, :new, :create, :edit, :update]
  resources :addresses, only: [:new, :create]
  # "+ Outro endereço" na lista de pets: cria o endereço e copia os filtros do endereço atual
  post "adoptions/:id/outro_endereco", to: "adoptions#outro_endereco", as: :outro_endereco
  resources :organizations, only: [:new, :create]

  # Reveal health status on /up that returns 200 if the app boots with no exceptions, otherwise 500.
  get "up" => "rails/health#show", as: :rails_health_check
end
