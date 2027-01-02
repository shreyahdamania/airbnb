Rails.application.routes.draw do
  devise_for :users
  # Define your application routes per the DSL in https://guides.rubyonrails.org/routing.html

  # Reveal health status on /up that returns 200 if the app boots with no exceptions, otherwise 500.
  # Can be used by load balancers and uptime monitors to verify that the app is live.
  get "up" => "rails/health#show", as: :rails_health_check

  # Render dynamic PWA files from app/views/pwa/* (remember to link manifest in application.html.erb)
  # get "manifest" => "rails/pwa#manifest", as: :pwa_manifest
  # get "service-worker" => "rails/pwa#service_worker", as: :pwa_service_worker

  resources :properties, only: [ :index, :show ] do
    resource :favorite, only: [ :create, :destroy ], module: :properties
    resources :bookings, only: [ :new ], module: :properties
  end

  resource :profile, only: [ :show ]
  resource :reservation, only: [ :show ]

  resources :reservations, only: [] do
    resources :reviews, only: [ :new, :create ]
  end

  get "/wishlist" => "wishlist#index"

  post "checkout" => "checkouts#create"
  get "checkout/success" => "checkouts#success"
  get "checkout/cancel" => "checkouts#cancel"

  post "/webhooks/stripe" => "webhooks#stripe"

  # Defines the root path route ("/")
  root "home#index"
end
