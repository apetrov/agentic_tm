Rails.application.routes.draw do
  get "AGENTS.md" => "docs#agents"
  get "up" => "rails/health#show", as: :rails_health_check

  resources :projects do
    resources :epics do
      resources :tasks do
        resources :comments
      end
    end
  end
end
