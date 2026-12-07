class FavoritesController < ApplicationController
  before_action :require_user
  before_action :set_recipe, except: :index

  def index
    @recipes = current_user.favorite_recipes.includes(:user).order("favorites.created_at DESC")
  end

  def create
    current_user.favorites.create_or_find_by!(recipe: @recipe)
    redirect_to @recipe, notice: "Recipe saved to favorites."
  end

  def destroy
    current_user.favorites.where(recipe: @recipe).delete_all
    redirect_to @recipe, status: :see_other, notice: "Recipe removed from favorites."
  end

  private

  def set_recipe
    @recipe = Recipe.find(params[:recipe_id])
  end
end
