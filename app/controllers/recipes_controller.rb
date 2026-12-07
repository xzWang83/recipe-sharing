class RecipesController < ApplicationController
  before_action :require_user, except: %i[index show]
  before_action :set_owned_recipe, only: %i[edit update destroy]

  def index
    filters = params.permit(:query, :difficulty, :max_minutes, :ingredient)
    @filters = filters.to_h.symbolize_keys
    @recipes = Recipe.filtered(**{ query: nil, difficulty: nil, max_minutes: nil, ingredient: nil }.merge(@filters))
      .includes(:user).order(created_at: :desc, id: :desc)
  end

  def show
    @recipe = Recipe.includes(:user, recipe_ingredients: :ingredient).find(params[:id])
    @comments = @recipe.comments.includes(:user).order(:created_at, :id)
    @comment = @recipe.comments.build
    @favorited = current_user&.favorites&.exists?(recipe: @recipe)
  end

  def new
    @recipe = current_user.recipes.build
    @recipe.recipe_ingredients.build
  end

  def create
    @recipe = current_user.recipes.build(recipe_params)
    if @recipe.save
      redirect_to @recipe, notice: "Recipe published."
    else
      render :new, status: :unprocessable_entity
    end
  end

  def edit
  end

  def update
    if @recipe.update(recipe_params)
      redirect_to @recipe, status: :see_other, notice: "Recipe updated."
    else
      render :edit, status: :unprocessable_entity
    end
  end

  def destroy
    @recipe.destroy!
    redirect_to root_path, status: :see_other, notice: "Recipe deleted."
  end

  private

  def set_owned_recipe
    @recipe = current_user.recipes.find(params[:id])
  end

  def recipe_params
    params.require(:recipe).permit(:title, :description, :difficulty, :minutes, :instructions,
      recipe_ingredients_attributes: %i[id ingredient_name quantity _destroy])
  end
end
