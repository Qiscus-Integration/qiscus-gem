# frozen_string_literal: true
module Qiscus
  module Omnichannel
    # Akses daftar channel.
    # Raise {Qiscus::Omnichannel::Error} kalau API balas status >= 400.
    class Channel < Resource
      # @return [Hash] body JSON utuh (semua tipe channel)
      def all
        @client.get("/api/v2/channels")
      end

      # @return [Array<Hash>] channel WhatsApp
      def wa_channels
        all.dig("data", "wa_channels") || []
      end

      # @return [Hash, nil] satu channel WA by id, atau nil
      def wa_channel(id)
        wa_channels.find { |channel| channel["id"].to_i == id.to_i }
      end
    end
  end
end
