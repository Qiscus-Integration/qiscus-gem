# frozen_string_literal: true
module Qiscus
  module Omnichannel
    # Operasi SDK (upload file).
    # Raise {Qiscus::Omnichannel::Error} kalau API balas status >= 400.
    class Sdk < Resource
      # Upload file dari URL.
      # @param headers [Hash] header tambahan untuk fetch URL sumber, opsional
      # @return [String, nil] URL hasil upload, atau nil kalau tidak ada
      def upload_from_url(url, headers = {})
        @client.post("/api/v2/sdk/upload_url",
                     body: { url: url, headers: headers },
                     mode: :upload).dig("results", "file", "url")
      end
    end
  end
end
