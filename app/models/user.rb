class User < ApplicationRecord
  ALLOWED_DOMAIN = "toptal.com".freeze

  has_many :projects, dependent: :nullify
  has_many :versions, dependent: :nullify

  validates :email, presence: true, uniqueness: { case_sensitive: false }

  # Upsert a user from an OmniAuth auth hash. Domain enforcement happens in
  # SessionsController before this is ever called.
  def self.from_omniauth(auth)
    user = find_or_initialize_by(provider: auth.provider, uid: auth.uid)
    user.email ||= auth.info.email
    user.assign_attributes(
      email: auth.info.email,
      name: auth.info.name,
      avatar_url: auth.info.image
    )
    user.save!
    user
  end

  def self.allowed_email?(email)
    email.to_s.downcase.end_with?("@#{ALLOWED_DOMAIN}")
  end
end
