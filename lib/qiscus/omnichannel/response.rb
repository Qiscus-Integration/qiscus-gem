# frozen_string_literal: true
require "json"

module Qiscus
  module Omnichannel
    module Response
      STATUS_ERRORS = {
        400 => Error::BadRequest,
        401 => Error::Unauthenticated,
        402 => Error::PaymentRequired,
        404 => Error::NotFound,
        429 => Error::TooManyRequests
      }.freeze

      def self.parse(http_response)
        status = http_response.code.to_i
        body = http_response.body.to_s

        raise error_for(status).new(status: status, body: body) if status >= 400

        parse_json(body)
      end

      def self.error_for(status)
        return STATUS_ERRORS[status] if STATUS_ERRORS.key?(status)
        status >= 500 ? Error::ServerError : Error::ClientError
      end

      def self.parse_json(body)
        return {} if body.strip.empty?
        JSON.parse(body)
      rescue JSON::ParserError
        {}
      end

      private_class_method :error_for, :parse_json
    end
  end
end
