class CommentsController < ApplicationController
  before_action :require_user
  before_action :set_recipe
  before_action :set_owned_comment, except: :create

  def create
    @comment = @recipe.comments.build(comment_params.merge(user: current_user))
    if @comment.save
      redirect_to recipe_path(@recipe, anchor: "comments"), notice: "Comment posted."
    else
      @comments = @recipe.comments.includes(:user).order(:created_at, :id)
      @favorited = current_user.favorites.exists?(recipe: @recipe)
      render "recipes/show", status: :unprocessable_entity
    end
  end

  def edit
  end

  def update
    if @comment.update(comment_params)
      redirect_to recipe_path(@recipe, anchor: "comments"), status: :see_other, notice: "Comment updated."
    else
      render :edit, status: :unprocessable_entity
    end
  end

  def destroy
    @comment.destroy!
    redirect_to recipe_path(@recipe, anchor: "comments"), status: :see_other, notice: "Comment deleted."
  end

  private

  def set_recipe
    @recipe = Recipe.find(params[:recipe_id])
  end

  def set_owned_comment
    @comment = current_user.comments.where(recipe: @recipe).find(params[:id])
  end

  def comment_params
    params.expect(comment: [:body])
  end
end
