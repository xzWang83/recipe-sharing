class Recipe < ApplicationRecord
  DIFFICULTIES = %w[Easy Medium Advanced].freeze

  belongs_to :user
  has_many :recipe_ingredients, -> { order(:id) }, dependent: :destroy, inverse_of: :recipe
  has_many :ingredients, through: :recipe_ingredients
  has_many :comments, dependent: :destroy
  has_many :favorites, dependent: :destroy

  accepts_nested_attributes_for :recipe_ingredients, allow_destroy: true,
    reject_if: ->(row) { row["id"].blank? && row["ingredient_name"].blank? && row["quantity"].blank? }

  validates :title, presence: true, length: { maximum: 100 }
  validates :description, presence: true, length: { maximum: 500 }
  validates :instructions, presence: true, length: { maximum: 10_000 }
  validates :difficulty, inclusion: { in: DIFFICULTIES }
  validates :minutes, numericality: { only_integer: true, in: 1..1440 }
  validate :require_ingredients

  def self.filtered(query:, difficulty:, max_minutes:, ingredient:)
    results = all
    results = results.where("LOWER(recipes.title) LIKE ? ESCAPE '!'", like_pattern(query)) if query.present?
    results = results.where(difficulty: difficulty) if difficulty.present?
    results = results.where("recipes.minutes <= ?", max_minutes.to_i) if max_minutes.to_i.positive?
    if ingredient.present?
      results = results.joins(:ingredients)
        .where("LOWER(ingredients.name) LIKE ? ESCAPE '!'", like_pattern(ingredient)).distinct
    end
    results
  end

  def self.like_pattern(value)
    "%#{sanitize_sql_like(value.to_s.strip.downcase, "!")}%"
  end
  private_class_method :like_pattern

  private

  def require_ingredients
    if recipe_ingredients.all?(&:marked_for_destruction?)
      errors.add(:base, "Add at least one ingredient.")
    end
  end
end
