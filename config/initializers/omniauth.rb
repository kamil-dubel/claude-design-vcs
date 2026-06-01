Rails.application.config.middleware.use OmniAuth::Builder do
  google = Rails.application.credentials.google || {}

  provider :google_oauth2,
           # Primary: encrypted credentials (`bin/rails credentials:edit`).
           # Fallback: ENV, so production/Kamal deploys can inject secrets.
           google[:client_id] || ENV["GOOGLE_CLIENT_ID"],
           google[:client_secret] || ENV["GOOGLE_CLIENT_SECRET"],
           {
             scope: "email,profile",
             # `hd` only hints Google's account chooser toward the domain.
             # Real enforcement lives in SessionsController#create.
             hd: User::ALLOWED_DOMAIN
           }
end

# Only allow the request phase to be triggered via POST (CSRF-protected by
# omniauth-rails_csrf_protection).
OmniAuth.config.allowed_request_methods = [ :post ]

# Redirect OmniAuth failures to our own handler instead of raising.
OmniAuth.config.on_failure = proc do |env|
  SessionsController.action(:failure).call(env)
end
