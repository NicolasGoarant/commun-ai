Rails.application.routes.draw do
  get "up" => "rails/health#show", as: :rails_health_check

  get "service-worker" => "rails/pwa#service_worker", as: :pwa_service_worker
  get "manifest" => "rails/pwa#manifest", as: :pwa_manifest

  root "pages#home"
  get "a-propos", to: "pages#a_propos", as: :a_propos
  get "newsletter", to: "pages#newsletter", as: :newsletter
  post "newsletter/subscribe", to: "newsletter#subscribe", as: :newsletter_subscribe
  get  "newsletter/confirmee", to: "newsletter#confirmee", as: :newsletter_confirmee

  resources :projets, only: [:index, :show], param: :slug

  namespace :api do
    namespace :v1 do
      resources :projets, only: [:index]
    end
  end
end
