class RecipeIngredient < ApplicationRecord
  belongs_to :recipe, inverse_of: :recipe_ingredients
  belongs_to :ingredient, optional: true

  validates :ingredient_name, presence: true, length: { maximum: 80 }
  validates :quantity, presence: true, length: { maximum: 60 }
  before_save :resolve_ingredient

  def ingredient_name
    @ingredient_name || ingredient&.name
  end

  def ingredient_name=(name)
    @ingredient_name = name.to_s.squish.downcase
    ingredient_id_will_change! if @ingredient_name != ingredient&.name
  end

  private

  def resolve_ingredient
    self.ingredient = Ingredient.create_or_find_by!(name: ingredient_name)
  end
end
