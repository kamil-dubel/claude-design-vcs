Rails.application.routes.draw do
  root "home#index"

  # Google OAuth
  get  "auth/:provider/callback", to: "sessions#create"
  get  "auth/failure",            to: "sessions#failure"
  post "logout",                  to: "sessions#destroy", as: :logout

  resources :projects, only: [ :index, :show, :new, :create, :destroy ] do
    resources :versions, only: [ :new, :create, :destroy ]
  end

  # Preview wrapper page: a topbar (with an entry-file switcher) framing the
  # design in an iframe.
  get   "versions/:id/preview", to: "previews#show",         as: :version_preview
  patch "versions/:id/entry",   to: "versions#update_entry", as: :version_entry

  # Live preview of an extracted version. The trailing-slash base lets the
  # design's relative asset URLs (e.g. `assets/app.js`) resolve correctly.
  get "versions/:id/files",       to: "previews#serve", as: :version_files
  get "versions/:id/files/*path", to: "previews#serve", format: false

  # Reveal health status on /up that returns 200 if the app boots with no exceptions, otherwise 500.
  get "up" => "rails/health#show", as: :rails_health_check
end
