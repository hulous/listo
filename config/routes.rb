Rails.application.routes.draw do
  devise_for :users

  root "pages#home"

  resources :lists do
    resources :tasks, only: %i[create edit update destroy] do
      patch :toggle, on: :member
    end
  end

  get "up" => "rails/health#show", as: :rails_health_check
end
