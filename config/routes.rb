Rails.application.routes.draw do
  resource :checkout, only: [ :show, :create ]

  resources :orders, only: [ :index, :show ] do
    member do
      post :pay, to: "payments#create"
      get :payment_success, to: "payments#success"
      get :payment_cancel, to: "payments#cancel"
    end
  end

  devise_for :customers, controllers: {
    sessions: "customers/sessions",
    registrations: "customers/registrations"
  }

  resources :categories, only: [ :index, :show ]

  devise_for :admin_users, ActiveAdmin::Devise.config
  ActiveAdmin.routes(self)

  get "/about", to: "pages#about"
  get "/contact", to: "pages#contact"

  root "products#index"

  resources :products, only: [ :index, :show ] do
    collection do
      get :search
    end
  end

  resource :cart, only: [ :show ] do
    post :add
    patch :update_item
    delete :remove
  end

  get "up" => "rails/health#show", as: :rails_health_check
end
