# frozen_string_literal: true
module Qiscus
  module Omnichannel
    # Broadcast template WhatsApp (HSM).
    # Raise {Qiscus::Omnichannel::Error} kalau API balas status >= 400.
    class Broadcast < Resource
      TEMPLATE_LIMIT = 50

      # Broadcast ke satu nomor.
      # @param variables [Hash, nil] variabel template, opsional
      # @return [Hash, nil] isi "data" dari response
      def send_client_broadcast(phone_number, channel_id, template_name, namespace, language, variables = nil)
        body = {
          channel_id: channel_id, template_name: template_name,
          namespace: namespace, language: language, phone_number: phone_number
        }
        body[:variables] = variables if present?(variables)
        @client.post("/api/v3/admin/broadcast/client", body: body)["data"]
      end

      # Broadcast ke banyak nomor.
      # @param phone_numbers [Array<String>]
      # @param variables [Hash, nil] opsional
      # @return [Hash, nil] isi "data" dari response
      def send_multiple_target(phone_numbers, channel_id, template_name, namespace, language, variables = nil)
        body = {
          channel_id: channel_id, template_name: template_name,
          namespace: namespace, language: language, phone_numbers: phone_numbers
        }
        body[:variables] = variables if present?(variables)
        @client.post("/api/v3/admin/broadcast/client", body: body)["data"]
      end

      # Daftar template HSM yang approved, otomatis paginate sampai habis.
      # @return [Array<Hash>]
      def list_templates
        templates = []
        page = 1
        loop do
          body = @client.get("/api/v2/admin/hsm",
                             query: { page: page, limit: TEMPLATE_LIMIT, approved: true })
          templates.concat(body.dig("data", "hsm_templates") || [])
          break if body.dig("meta", "total_page").to_i <= page
          page += 1
        end
        templates
      end

      private

      def present?(value)
        !value.nil? && value != "" && !(value.respond_to?(:empty?) && value.empty?)
      end
    end
  end
end
