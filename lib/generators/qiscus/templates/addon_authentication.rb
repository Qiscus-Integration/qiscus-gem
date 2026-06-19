require "jwt"

module Qiscus
  module AddonAuthentication
    extend ActiveSupport::Concern

    # Use as a before_action in controllers that require a logged-in app.
    def authenticate_user
      id = session[:current_app]
      @current_app = Omnichannel.find_by(id: id) if id
      redirect_to "/logout" unless @current_app
    end

    # Convenience: a ready-to-use Qiscus API client for the current app.
    def current_app_client
      @current_app&.client
    end

    def logout
      reset_session
      render(json: { message: "session expired" }, status: 403)
    end

    private

    def decode_jwt(token)
      return nil if token.blank?
      JWT.decode(token, Qiscus::Addon.config.jwt_secret, true, { algorithm: "HS256" }).first
    rescue JWT::DecodeError
      nil
    end
  end
end
