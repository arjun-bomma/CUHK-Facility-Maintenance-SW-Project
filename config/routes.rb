Rails.application.routes.draw do
  # Authentication
  get    "/login",  to: "sessions#new"
  post   "/login",  to: "sessions#create"
  delete "/logout", to: "sessions#destroy"

  # Root goes to the current user's dashboard (reporter or staff).
  root "home#index"

  # Facilities (staff queue for a given facility)
  get "/facilities/:id", to: "facilities#show", as: :facility

  # Maintenance requests (reporter submission + staff triage)
  resources :requests, only: %i[index show new create edit update] do
    member do
      post :assign
      post :resolve
      post :reopen
    end
  end

  # Health check for the deployment platform
  get "/up", to: "rails/health#show", as: :rails_health_check
end
