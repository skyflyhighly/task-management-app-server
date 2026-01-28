Rails.application.routes.draw do
  namespace :api do
    # Health check endpoint
    get "health", to: "health#show"

    # Task resources
    resources :tasks
  end
end