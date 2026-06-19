# frozen_string_literal: true
module Qiscus
  module Omnichannel
    # Operasi terhadap contact.
    # Raise {Qiscus::Omnichannel::Error} kalau API balas status >= 400.
    class Contact < Resource
      # Set custom property pada contact.
      # @return [Hash] body JSON utuh
      def set_properties(contact_id, key, value)
        @client.post("/api/v2/contacts/properties/#{contact_id}",
                     body: { label: key, value: value })
      end
    end
  end
end
