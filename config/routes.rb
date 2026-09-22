Rails.application.routes.draw do
  devise_for :admin_users, skip: [:registrations]
  namespace :admin do
    root to: "dashboard#show"
    resources :products do
      resource :inventory_source, controller: "inventory_sources", only: [:new, :create, :edit, :update]
      resource :recommendations, controller: "product_recommendations", only: [:edit, :update]
      resources :options, controller: "product_options", except: [:show] do
        resources :values, controller: "product_option_values", except: [:show]
      end
      resources :variants, controller: "product_variants", except: [:show]
    end
    resources :orders, only: [:index, :show, :update]
    resource :settings, only: [:show, :update]
    resources :page_sections, except: [:show]
    resources :coupons, except: [:show]
    resources :delivery_rules, except: [:show]
    resources :bundles do
      post :duplicate, on: :member
    end
    resources :collections, except: [:show]
    resources :customers, only: [:index, :show]
    resources :reviews, only: [:index, :show, :update]
    resources :static_pages, except: [:show]
    resources :navigation_items, except: [:show]
    resources :newsletter_subscribers, only: [:index, :destroy]
  end
  # Define your application routes per the DSL in https://guides.rubyonrails.org/routing.html

  # Reveal health status on /up that returns 200 if the app boots with no exceptions, otherwise 500.
  # Can be used by load balancers and uptime monitors to verify that the app is live.
  get "up" => "rails/health#show", as: :rails_health_check

  # Render dynamic PWA files from app/views/pwa/* (remember to link manifest in application.html.erb)
  # get "manifest" => "rails/pwa#manifest", as: :pwa_manifest
  # get "service-worker" => "rails/pwa#service_worker", as: :pwa_service_worker

  # Defines the root path route ("/")
  root "storefront#home"
  get "shop", to: "storefront#shop", as: :shop
  get "search", to: "storefront#shop", as: :search
  get "products/:slug", to: "storefront#product", as: :product
  get "bundles", to: "storefront#bundles", as: :bundles
  get "bundles/:slug", to: "storefront#bundle", as: :bundle
  get "collections/:slug", to: "storefront#collection", as: :collection
  get "pages/:slug", to: "storefront#static_page", as: :static_page
  get "delivery_check", to: "storefront#delivery_check", as: :delivery_check
  resource :cart, only: :show
  resources :cart_items, only: [:create, :update, :destroy]
  resource :checkout, only: [:show, :create]
  post "checkout/coupon", to: "checkouts#apply_coupon", as: :checkout_coupon
  get "orders/confirmation", to: "checkouts#confirmation", as: :order_confirmation
  resource :customer_session, only: [:new, :create, :destroy]
  resources :customers, only: [:new, :create]
  resource :account, only: :show
  resources :account_orders, only: [:show] do
    post :reorder, on: :member
  end
  resources :customer_addresses, except: [:show]
  resource :wishlist, only: :show
  resources :wishlist_items, only: [:create, :destroy]
  resources :reviews, only: :create
  resources :newsletter_subscribers, only: :create
end
