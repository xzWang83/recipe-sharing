demo_password = ENV["DEMO_PASSWORD"].presence
if Rails.env.production? && demo_password.nil?
  abort "Set DEMO_PASSWORD for the sample accounts before running db:seed in production."
end
demo_password ||= "PantryDemo2026!"

maya = User.find_or_create_by!(email: "maya@example.com") do |user|
  user.name = "Maya Chen"
  user.password = demo_password
end

leo = User.find_or_create_by!(email: "leo@example.com") do |user|
  user.name = "Leo Rivera"
  user.password = demo_password
end

recipes = [
  {
    user: maya, title: "Lemon Garlic Pasta", difficulty: "Easy", minutes: 25,
    description: "A bright, silky weeknight pasta with lemon, garlic and parmesan.",
    instructions: "1. Cook pasta in salted water. Reserve 1 cup of the cooking water.\n2. Warm olive oil and gently fry the garlic.\n3. Toss the drained pasta with lemon, parmesan and enough pasta water to coat.",
    ingredients: [["spaghetti", "8 oz"], ["garlic", "3 cloves"], ["lemon", "1"], ["parmesan", "½ cup"], ["olive oil", "2 tbsp"]]
  },
  {
    user: leo, title: "Crispy Chickpea Bowls", difficulty: "Easy", minutes: 30,
    description: "Paprika-roasted chickpeas and cucumber over warm rice.",
    instructions: "1. Heat the oven to 425°F (220°C). Pat the chickpeas dry.\n2. Toss with olive oil and paprika and roast for 20 minutes.\n3. Serve over cooked rice with chopped cucumber.",
    ingredients: [["chickpeas", "1 can"], ["rice", "2 cups cooked"], ["cucumber", "1"], ["paprika", "1 tsp"], ["olive oil", "1 tbsp"]]
  },
  {
    user: maya, title: "Tomato and Lentil Stew", difficulty: "Medium", minutes: 45,
    description: "A hearty one-pot stew with green lentils and pantry tomatoes.",
    instructions: "1. Soften diced onion and garlic in a heavy pot.\n2. Add tomatoes, rinsed lentils and broth.\n3. Simmer for about 35 minutes, until the lentils are tender.",
    ingredients: [["green lentils", "1 cup"], ["crushed tomatoes", "1 can"], ["garlic", "2 cloves"], ["onion", "1"], ["vegetable broth", "4 cups"]]
  }
]

pasta, bowls, stew = recipes.map do |data|
  ingredient_rows = data.fetch(:ingredients).map { |name, quantity| { ingredient_name: name, quantity: quantity } }
  data.fetch(:user).recipes.find_or_create_by!(title: data.fetch(:title)) do |recipe|
    recipe.assign_attributes(data.except(:user, :title, :ingredients).merge(recipe_ingredients_attributes: ingredient_rows))
  end
end

pasta.comments.find_or_create_by!(user: leo, body: "A little extra lemon zest worked well for me.")
bowls.comments.find_or_create_by!(user: maya, body: "I served this with leftover rice and added a spoonful of yogurt.")
stew.comments.find_or_create_by!(user: leo, body: "This held up nicely for lunch the next day.")
maya.favorites.create_or_find_by!(recipe: bowls)
leo.favorites.create_or_find_by!(recipe: pasta)
