Rails.application.routes.draw do
  root "recipes#index"
  get "up" => "rails/health#show"
  resource :account, only: %i[new create]
  resource :session, only: %i[new create destroy]
  resources :favorites, only: :index
  resources :recipes do
    resource :favorite, only: %i[create destroy]
    resources :comments, only: %i[create edit update destroy]
  end
end
