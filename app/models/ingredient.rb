class Ingredient < ApplicationRecord
  has_many :recipe_ingredients, dependent: :restrict_with_exception
  has_many :recipes, through: :recipe_ingredients

  normalizes :name, with: ->(name) { name.squish.downcase }
  validates :name, presence: true, length: { maximum: 80 }
end
