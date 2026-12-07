require "test_helper"

class PantryPagesTest < ActionDispatch::IntegrationTest
  PASSWORD = "test-password-2026"

  setup do
    @owner = User.create!(name: "Owner", email: "owner@example.com", password: PASSWORD)
    @guest = User.create!(name: "Guest", email: "guest@example.com", password: PASSWORD)
    @recipe = @owner.recipes.create!(recipe_attributes)
  end

  test "signup, persistent session and logout" do
    get new_account_path
    assert_response :success
    post account_path, params: { user: { name: "Mina", email: "MINA@example.com",
      password: PASSWORD, password_confirmation: PASSWORD } }
    assert_redirected_to root_path
    follow_redirect!
    assert_select ".identity", "Mina"
    get new_recipe_path
    assert_response :success
    delete session_path
    assert_redirected_to root_path
    get new_recipe_path
    assert_redirected_to new_session_path
  end

  test "recipe CRUD, nested ingredients and invalid submissions" do
    login_as(@owner)
    get new_recipe_path
    assert_response :success
    invalid = recipe_attributes.merge(recipe_ingredients_attributes: [])
    post recipes_path, params: { recipe: invalid }
    assert_response :unprocessable_entity

    post recipes_path, params: { recipe: recipe_attributes.merge(title: "New pasta") }
    recipe = Recipe.find_by!(title: "New pasta")
    assert_redirected_to recipe
    follow_redirect!
    assert_select "h1", "New pasta"
    assert_select ".ingredients li", /garlic/
    get edit_recipe_path(recipe)
    assert_response :success

    row = recipe.recipe_ingredients.first
    patch recipe_path(recipe), params: { recipe: { title: "Updated pasta",
      recipe_ingredients_attributes: [{ id: row.id, ingredient_name: "lemon", quantity: "1" },
        { ingredient_name: "basil", quantity: "4 leaves" }] } }
    assert_redirected_to recipe
    assert_equal ["lemon", "basil"], recipe.reload.ingredients.pluck(:name)

    patch recipe_path(recipe), params: { recipe: { recipe_ingredients_attributes: [{ id: row.id, _destroy: "1" }] } }
    assert_redirected_to recipe
    assert_equal ["basil"], recipe.reload.ingredients.pluck(:name)
    assert_difference("Recipe.count", -1) { delete recipe_path(recipe) }
    assert_redirected_to root_path
  end

  test "comments support CRUD and enforce ownership on both resources" do
    login_as(@guest)
    assert_no_changes -> { @recipe.reload.title } do
      patch recipe_path(@recipe), params: { recipe: { title: "Other title" } }
      assert_response :not_found
    end
    delete recipe_path(@recipe)
    assert_response :not_found
    post recipe_comments_path(@recipe), params: { comment: { body: " " } }
    assert_response :unprocessable_entity
    post recipe_comments_path(@recipe), params: { comment: { body: "Great recipe." } }
    comment = @guest.comments.first!
    follow_redirect!
    assert_select ".comment p", "Great recipe."
    get edit_recipe_comment_path(@recipe, comment)
    assert_response :success
    patch recipe_comment_path(@recipe, comment), params: { comment: { body: "Even better with lemon." } }
    assert_equal "Even better with lemon.", comment.reload.body

    login_as(@owner)
    delete recipe_comment_path(@recipe, comment)
    assert_response :not_found
    login_as(@guest)
    assert_difference("Comment.count", -1) { delete recipe_comment_path(@recipe, comment) }
  end

  test "ingredient and difficulty filters combine and favorites are private" do
    get recipes_path, params: { ingredient: "GARLIC", difficulty: "Easy", max_minutes: 30 }
    assert_select "h3", @recipe.title
    get recipes_path, params: { ingredient: "garlic", difficulty: "Advanced" }
    assert_select "h3", count: 0

    login_as(@guest)
    assert_difference("Favorite.count", 1) { post recipe_favorite_path(@recipe) }
    assert_no_difference("Favorite.count") { post recipe_favorite_path(@recipe) }
    get favorites_path
    assert_select "h3", @recipe.title
    login_as(@owner)
    get favorites_path
    assert_select "h3", count: 0
    login_as(@guest)
    assert_difference("Favorite.count", -1) { delete recipe_favorite_path(@recipe) }
  end

  private

  def login_as(user)
    post session_path, params: { session: { email: user.email, password: PASSWORD } }
    assert_redirected_to root_path
  end

  def recipe_attributes
    { title: "Garlic pasta", description: "A quick dinner.", instructions: "Cook and toss.",
      difficulty: "Easy", minutes: 25,
      recipe_ingredients_attributes: [{ ingredient_name: "garlic", quantity: "2 cloves" }] }
  end
end
