Rails.application.routes.draw do
  # Reveal health status on /up that returns 200 if the app boots with no exceptions, otherwise 500.
  get "up" => "rails/health#show", as: :rails_health_check

  root "contents#index"

  resources :contents
  resources :languages, only: %i[new create destroy] do
    get :contents, on: :member, to: "contents#by_language"
  end
end
