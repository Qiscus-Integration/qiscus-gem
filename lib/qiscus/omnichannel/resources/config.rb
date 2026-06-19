# frozen_string_literal: true
module Qiscus
  module Omnichannel
    # Konfigurasi app (webhook, office hours). Butuh admin_token.
    # Raise {Qiscus::Omnichannel::Error} kalau API balas status >= 400.
    class Config < Resource
      # @return [Hash] body JSON utuh
      def get_webhook_new_session
        @client.get("/api/v2/app/config/new_session_webhook", mode: :admin)
      end

      # @param target [String] URL webhook
      # @param enable [Boolean]
      # @return [Hash] body JSON utuh
      def set_webhook_new_session(target, enable)
        @client.post("/api/v2/app/config/new_session_webhook",
                     body: { enabled: enable, url: target }, mode: :admin)
      end

      # @return [Hash] body JSON utuh
      def get_office_hours
        @client.get("/api/v1/admin/office_hours")
      end
    end
  end
end
