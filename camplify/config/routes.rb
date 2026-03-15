Rails.application.routes.draw do
  # Define your application routes per the DSL in https://guides.rubyonrails.org/routing.html

  # Reveal health status on /up that returns 200 if the app boots with no exceptions, otherwise 500.
  # Can be used by load balancers and uptime monitors to verify that the app is live.
  get "up" => "rails/health#show", as: :rails_health_check

  post "/signup", to: "authentication#signup"
  post "/login", to: "authentication#login"

  resources :listings, only: [ :index, :show, :create, :update, :destroy ] do
    resources :bookings, only: [ :create ]
    resources :messages, only: [ :index, :create ]
  end

  resources :bookings, only: [ :index ] do
    member do
      patch :confirm
      patch :reject
    end
  end
end
