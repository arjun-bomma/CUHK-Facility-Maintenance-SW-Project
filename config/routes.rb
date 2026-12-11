Rails.application.routes.draw do
  get    "/login",  to: "sessions#new"
  post   "/login",  to: "sessions#create"
  delete "/logout", to: "sessions#destroy"

  root "home#index"

  get "/facilities/:id", to: "facilities#show", as: :facility

  resources :requests, only: %i[index show new create edit update] do
    member do
      post :assign
      post :resolve
      post :reopen
    end
  end

  get "/up", to: "rails/health#show", as: :rails_health_check
end
