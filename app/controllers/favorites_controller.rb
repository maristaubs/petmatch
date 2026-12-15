class FavoritesController < ApplicationController
  # favoritos são de quem adota
  before_action :so_quem_adota
  def index
    @favorites = current_user.favorites.includes(:pet).order(created_at: :desc)
    # para mostrar a distância nos cards, como na lista de pets
    @adoption = adoption_escolhida
  end

  def create
    @pet = Pet.find(params[:pet_id])
    @favorite = Favorite.new
    @favorite.user = current_user
    @favorite.pet = @pet
    @favorite.save
    # salvar pode ser na página do pet ou no coração do card da lista
    redirect_back fallback_location: pet_path(@pet)
  end

  def destroy
    @favorite = current_user.favorites.find(params[:id])
    @favorite.destroy
    # tirar dos favoritos pode ser na página do pet, no card da lista ou na lista de favoritos
    redirect_back fallback_location: favorites_path
  end
end
