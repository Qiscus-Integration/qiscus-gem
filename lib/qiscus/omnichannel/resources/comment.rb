# frozen_string_literal: true
module Qiscus
  module Omnichannel
    # Akses comment/pesan dalam room (lewat SDK host).
    # Raise {Qiscus::Omnichannel::Error} kalau API balas status >= 400.
    class Comment < Resource
      PAGE_SIZE = 20

      # Ambil semua comment di room, otomatis paginate sampai habis.
      # @return [Array<Hash>] daftar comment (kosong kalau tidak ada)
      def load_by_room(room_id)
        comments = []
        page = 1
        loop do
          batch = @client.get("/api/v2.1/rest/load_comments",
                              query: { room_id: room_id, page: page },
                              mode: :sdk).dig("results", "comments") || []
          comments.concat(batch)
          break if batch.size < PAGE_SIZE
          page += 1
        end
        comments
      end
    end
  end
end
