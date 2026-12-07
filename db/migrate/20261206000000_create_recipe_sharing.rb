class CreateRecipeSharing < ActiveRecord::Migration[8.1]
  def change
    create_table :users do |t|
      t.string :name, null: false
      t.string :email, null: false, index: { unique: true }
      t.string :password_digest, null: false
      t.timestamps
    end

    create_table :recipes do |t|
      t.references :user, null: false, foreign_key: true
      t.string :title, null: false
      t.text :description, null: false
      t.text :instructions, null: false
      t.string :difficulty, null: false
      t.integer :minutes, null: false
      t.timestamps
    end

    create_table :ingredients do |t|
      t.string :name, null: false, index: { unique: true }
      t.timestamps
    end

    create_table :recipe_ingredients do |t|
      t.references :recipe, null: false, foreign_key: true
      t.references :ingredient, null: false, foreign_key: true
      t.string :quantity, null: false
      t.timestamps
    end

    create_table :comments do |t|
      t.references :recipe, null: false, foreign_key: true
      t.references :user, null: false, foreign_key: true
      t.text :body, null: false
      t.timestamps
    end

    create_table :favorites do |t|
      t.references :recipe, null: false, foreign_key: true
      t.references :user, null: false, foreign_key: true
      t.index %i[user_id recipe_id], unique: true
      t.timestamps
    end
  end
end
