Rails.application.routes.draw do
  root "books#index"

  # Devise routing
  devise_for :users, controllers: {
    sessions:      "users/sessions",
    registrations: "users/registrations"
  }

  # User resource
  resources :users, only: [:show, :edit, :update]

  # Book resource
  resources :books do
    resources :reviews, only: [:new, :create, :destroy]
    resources :borrows, only: [:create]
  end

  # Classified Resources
  resources :categories

  # Borrowing Management
  resources :borrows, only: [:index, :update, :destroy]

  # ===== API Namespace =====
  namespace :api do
    namespace :v1 do
      # API Authentication
      post   "auth/login",    to: "auth#login"
      post   "auth/register", to: "auth#register"
      delete "auth/logout",   to: "auth#logout"

      # API Resources
      resources :books,      only: [:index, :show, :create, :update, :destroy]
      resources :categories, only: [:index, :show, :create, :destroy]
      resources :borrows,    only: [:index, :create, :update, :destroy]
      resources :reviews,    only: [:index, :create, :destroy]
      resources :users,      only: [:show, :update]
    end
  end
end