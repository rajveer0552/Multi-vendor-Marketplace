# frozen_string_literal: true

Rails.application.routes.draw do
  devise_for :users, skip: :all

  get "up" => "rails/health#show", as: :rails_health_check

  namespace :api do
    namespace :v1 do
      get "health", to: "health#show"
      resources :categories, only: %i[index show]

      resources :inventories, only: %i[index show update] do
        member do
          post :adjust
          get :movements
        end
      end

      namespace :catalogue do
        resources :products, only: %i[index show]
        resources :categories, only: :index
        resources :vendors, only: :index
      end

      resources :addresses, only: %i[index show create update destroy] do
        member do
          patch :set_default_shipping
          patch :set_default_billing
        end
      end

      resources :orders, only: %i[index show create] do
        collection do
          post :checkout_preview
        end
        member do
          post :cancel
        end
        resource :payment, only: %i[create show], controller: "payments"
      end

      get "payments/config", to: "payments#stripe_config"

      namespace :webhooks do
        post "stripe", to: "stripe#create"
      end

      resources :vendor_orders, only: %i[index show] do
        member do
          patch :advance
        end
      end

      resource :cart, only: :show do
        delete :clear

        resources :items,
                  controller: "cart_items",
                  only: %i[create update destroy]
      end

      resources :products, only: %i[index show create update destroy] do
        resources :images,
                  only: %i[create destroy],
                  controller: "products/images"
      end
      namespace :auth do
        get "csrf", to: "csrf#show"
        post "register", to: "registrations#create"
        get "me", to: "users#show"

        devise_scope :user do
          post "login", to: "sessions#create"
          delete "logout", to: "sessions#destroy"
        end
      end

      namespace :dashboard do
        get "customer", to: "/api/v1/dashboards#customer"
        get "vendor", to: "/api/v1/dashboards#vendor"
        get "admin", to: "/api/v1/dashboards#admin"
      end

      resource :vendor_profile, only: %i[show create]

      namespace :admin do
        resources :categories, only: %i[create update]

        resources :orders, only: %i[index show] do
          member do
            patch :transition
            patch :update_payment_status
          end
        end

        resources :products, only: [] do
          patch :deactivate, on: :member
        end
        resources :vendor_profiles, only: %i[index show] do
          member do
            patch :approve
            patch :reject
          end
        end
      end
    end
  end
end
