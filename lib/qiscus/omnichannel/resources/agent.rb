# frozen_string_literal: true
module Qiscus
  module Omnichannel
    # Operasi terhadap agent.
    # Raise {Qiscus::Omnichannel::Error} kalau API balas status >= 400.
    class Agent < Resource
      PAGE_LIMIT = 20

      # Satu halaman agent.
      # @return [Hash] body JSON utuh; agents di dig("data","agents")
      def list(page:, limit:)
        @client.get("/api/v2/admin/agents", query: { page: page, limit: limit })
      end

      # Semua agent, otomatis paginate sampai habis.
      # @return [Array<Hash>]
      def all
        agents = []
        page = 1
        loop do
          body = list(page: page, limit: PAGE_LIMIT)
          agents.concat(body.dig("data", "agents") || [])
          total = body.dig("meta", "total_count").to_i
          break if page * PAGE_LIMIT >= total
          page += 1
        end
        agents
      end

      # Agent yang tersedia untuk di-assign ke room. Butuh admin_token.
      # @return [Array<Hash>] (kosong kalau tidak ada)
      def available(room_id)
        @client.get("/api/v2/admin/service/available_agents",
                    query: { room_id: room_id, is_available_in_room: false },
                    mode: :admin).dig("data", "agents") || []
      end
    end
  end
end
