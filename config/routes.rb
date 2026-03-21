Rails.application.routes.draw do
  get "up" => "rails/health#show", as: :rails_health_check

  resources :projects do
    resources :epics do
      resources :tasks do
        resources :comments
      end
    end
  end
end
