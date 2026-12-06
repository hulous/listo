Rails.application.routes.draw do
  mount ActionCable.server => "/cable"

  devise_for :users

  root "pages#home"

  resources :lists do
    resources :memberships, only: %i[create update destroy]

    resources :tasks, only: %i[create edit update destroy] do
      member do
        patch :toggle
        patch :move
      end
    end
  end

  get "up" => "rails/health#show", as: :rails_health_check

  # One-click unsubscribe from reminder emails (token-based, no sign-in).
  get  "unsubscribe/:token" => "unsubscribes#show", as: :unsubscribe
  post "unsubscribe/:token" => "unsubscribes#create"
end
