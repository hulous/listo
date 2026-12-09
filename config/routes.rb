Rails.application.routes.draw do
  mount Rswag::Api::Engine => "/api-docs"
  mount Rswag::Ui::Engine => "/api-docs"

  mount ActionCable.server => "/cable"

  devise_for :users, controllers: {
    sessions: "users/sessions",
    passwords: "users/passwords",
    registrations: "users/registrations"
  }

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

  # Personal access tokens for the JSON API.
  resources :api_tokens, only: %i[index create destroy], path: "settings/api_tokens"

  # Versioned JSON API. A future v2 can live next to v1 without breaking clients.
  namespace :api, defaults: { format: :json } do
    namespace :v1 do
      resources :lists, only: %i[index show create update destroy] do
        resources :tasks, only: %i[index show create update destroy]
      end
    end
  end

  get "up" => "rails/health#show", as: :rails_health_check

  # One-click unsubscribe from reminder emails (token-based, no sign-in).
  get  "unsubscribe/:token" => "unsubscribes#show", as: :unsubscribe
  post "unsubscribe/:token" => "unsubscribes#create"
end
