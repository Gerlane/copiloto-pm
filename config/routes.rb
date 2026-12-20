Rails.application.routes.draw do
  root "tickets#index"

  resources :tickets, only: %i[index new create show] do
    member do
      post :approve
      post :reprocess
    end
  end

  get "up" => "rails/health#show", as: :rails_health_check
end
