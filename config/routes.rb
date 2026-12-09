Rails.application.routes.draw do
  get 'up' => 'rails/health#show', as: :rails_health_check

  devise_for :users

  post 'demo_session', to: 'demo_sessions#create', as: :demo_session
  patch 'locale', to: 'preferences#update_locale', as: :update_locale
  patch 'currency', to: 'preferences#update_currency', as: :update_currency

  get 'dashboard', to: 'dashboard#index', as: :dashboard
  post 'ai_insights', to: 'ai_insights#create', as: :ai_insights

  resources :categories do
    resources :payments, only: %i[new create]
  end

  resources :transactions, except: [:show]

  devise_scope :user do
    authenticated :user do
      root to: 'dashboard#index', as: :authenticated_root
    end
    unauthenticated :user do
      root to: 'splash#index', as: :unauthenticated_root
    end
  end
end
