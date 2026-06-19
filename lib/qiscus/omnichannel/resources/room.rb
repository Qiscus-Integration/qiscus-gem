# frozen_string_literal: true
module Qiscus
  module Omnichannel
    # Operasi terhadap room/percakapan.
    # Semua method raise {Qiscus::Omnichannel::Error} kalau API balas status >= 400.
    class Room < Resource
      # @return [Hash] body JSON utuh; user_properties di dig("data","extras","user_properties")
      def get_additional_info(room_id)
        @client.get("/api/v1/qiscus/room/#{room_id}/user_info")
      end

      # @param properties [Array<Hash>] replace seluruh user_properties
      # @return [Hash] body JSON utuh
      def set_additional_info(properties, room_id)
        @client.post("/api/v1/qiscus/room/#{room_id}/user_info",
                     body: { user_properties: properties })
      end

      # Merge properties baru ke yang sudah ada (uniq), tidak menghapus yang lama.
      # @param properties [Array<Hash>]
      # @return [Hash] body JSON utuh
      def add_additional_info(properties, room_id)
        existing = get_additional_info(room_id).dig("data", "extras", "user_properties")
        properties = (properties + existing).uniq if existing
        set_additional_info(properties, room_id)
      end

      # Assign agent spesifik ke room.
      # @return [Hash] body JSON utuh
      def assign_agent(agent_id, room_id)
        @client.post("/api/v1/admin/service/assign_agent",
                     body: { room_id: room_id, agent_id: agent_id })
      end

      # Serahkan pemilihan agent ke allocator bawaan Qiscus.
      # @return [Hash] body JSON utuh
      def allocate_agent(room_id)
        @client.post("/api/v1/admin/service/allocate_assign_agent",
                     body: { room_id: room_id, ignore_agent_availability: false })
      end

      # @return [Hash] body JSON utuh
      def tag(room_id, name)
        @client.post("/api/v2/room_tags/#{room_id}", body: { tag: name })
      end

      # Tandai room selesai.
      # @param notes [String, nil] catatan opsional
      # @return [Hash] body JSON utuh
      def resolved(room_id, notes = nil)
        body = { room_id: room_id, last_comment_id: 0 }
        body[:notes] = notes if notes
        @client.post("/api/v1/admin/service/mark_as_resolved", body: body)
      end

      # @return [Hash, nil] hash "customer_room", atau nil kalau tidak ada
      def customer(room_id)
        @client.get("/api/v2/customer_rooms/#{room_id}").dig("data", "customer_room")
      end

      # Nyalakan/matikan bot di room (mis. saat handover ke human).
      # @param enable [Boolean]
      # @return [Hash] body JSON utuh
      def activate_bot(room_id, enable)
        @client.post("/bot/#{room_id}/activate", body: { is_active: enable })
      end
    end
  end
end
