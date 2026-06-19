Qiscus::Addon.configure do |c|
  c.jwt_secret = ENV["QISCUS_ADDON_JWT"]
  c.base_url   = ENV.fetch("QISCUS_BASE_URL", "https://multichannel-api.qiscus.com")
end
