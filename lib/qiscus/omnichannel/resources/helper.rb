# frozen_string_literal: true
module Qiscus
  module Omnichannel
    # Util lokal (tidak melakukan HTTP request).
    class Helper < Resource
      # Ubah additional_info dari webhook button jadi hash key=>value.
      # @param webhook_button [Hash]
      # @return [Hash, nil] hash key=>value, atau nil kalau tidak ada additional_info
      def additional_info_from(webhook_button)
        info = webhook_button["additional_info"]
        return nil unless info
        info.to_h { |entry| [entry["key"], entry["value"]] }
      end
    end
  end
end
