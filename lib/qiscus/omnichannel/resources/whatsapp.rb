# frozen_string_literal: true
module Qiscus
  module Omnichannel
    # Kirim pesan WhatsApp langsung (di luar bot).
    # Raise {Qiscus::Omnichannel::Error} kalau API balas status >= 400.
    class Whatsapp < Resource
      # Kirim pesan text.
      # @return [Hash] body JSON utuh
      def send_text(phone_number, message, channel_id)
        send_message(
          { recipient_type: "individual", to: phone_number, type: "text", text: { body: message } },
          channel_id
        )
      end

      # Kirim payload mentah ke endpoint messages.
      # @param payload [Hash]
      # @return [Hash] body JSON utuh
      def send_message(payload, channel_id)
        @client.post(messages_path(channel_id), body: payload)
      end

      # Kirim interactive flow.
      # @param flow [Hash] payload interactive
      # @return [Hash] body JSON utuh
      def send_flow(phone_number, channel_id, flow)
        send_message(
          { recipient_type: "individual", to: phone_number.to_s, type: "interactive", interactive: flow },
          channel_id
        )
      end

      private

      def messages_path(channel_id)
        "/whatsapp/v1/#{@client.app_code}/#{channel_id}/messages"
      end
    end
  end
end
