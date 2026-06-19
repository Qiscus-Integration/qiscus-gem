class Omnichannel < ApplicationRecord
  validates :code, uniqueness: true
  validates :code, :secret, :admin_token_long, :admin_email, presence: true

  # Build a Qiscus Omnichannel API client from this app's stored credentials.
  def client
    Qiscus::Omnichannel::Client.new(
      app_code: code,
      app_secret: secret,
      admin_token: admin_token_long,
      base_url: Qiscus::Addon.config.base_url
    )
  end
end
