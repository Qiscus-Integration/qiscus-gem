# frozen_string_literal: true
module Qiscus
  module Omnichannel
    # Operasi bot (kirim pesan & handover).
    # Raise {Qiscus::Omnichannel::Error} kalau API balas status >= 400.
    class Bot < Resource
      ADMIN_EMAIL_SUFFIX = "_admin@qismo.com"

      # Handover room ke divisi/role tertentu.
      # @return [Hash] body JSON utuh
      def assign_division(division, room_id)
        @client.post("/#{@client.app_code}/bot/#{room_id}/hand_over_to_role",
                     body: { role: division }, mode: :bot)
      end

      # Kirim pesan text sebagai bot.
      # @return [Hash] body JSON utuh
      def send_message(message, room_id)
        @client.post("/#{@client.app_code}/bot",
                     body: {
                       sender_email: "#{@client.app_code}#{ADMIN_EMAIL_SUFFIX}",
                       message: message,
                       type: "text",
                       room_id: room_id
                     },
                     mode: :bot)
      end

      # Kirim interactive message (WhatsApp) lewat bot.
      # @param payload [Hash] payload interactive sesuai format WhatsApp
      # @return [Hash] body JSON utuh
      def send_interactive(channel_id, payload)
        @client.post("/whatsapp/v1/#{@client.app_code}/#{channel_id}/messages", body: payload)
      end
    end
  end
end
