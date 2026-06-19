# frozen_string_literal: true
module Qiscus
  module Omnichannel
    class Error < StandardError
      attr_reader :status, :body

      def initialize(message = nil, status: nil, body: nil)
        @status = status
        @body = body
        super(message || default_message)
      end

      def default_message
        "Qiscus Omnichannel API error"
      end

      class ClientError < Error; end
      class ServerError < Error
        def default_message = "Server Error"
      end

      class BadRequest < ClientError
        def default_message = "Bad Request"
      end
      class Unauthenticated < ClientError
        def default_message = "Unauthenticated"
      end
      class PaymentRequired < ClientError
        def default_message = "Payment Required"
      end
      class NotFound < ClientError
        def default_message = "Resource Not Found"
      end
      class TooManyRequests < ClientError
        def default_message = "Too Many Requests"
      end
    end
  end
end
