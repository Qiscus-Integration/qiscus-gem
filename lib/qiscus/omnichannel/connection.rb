# frozen_string_literal: true
require "net/http"
require "uri"
require "json"

module Qiscus
  module Omnichannel
    class Connection
      METHODS = {
        get: Net::HTTP::Get,
        post: Net::HTTP::Post,
        delete: Net::HTTP::Delete
      }.freeze

      def initialize(host)
        @host = host
      end

      def request(method, path, headers: {}, query: nil, body: nil)
        uri = build_uri(path, query)
        req = METHODS.fetch(method).new(uri)
        req["Content-Type"] = "application/json"
        headers.each { |k, v| req[k.to_s] = v }
        req.body = JSON.generate(body) unless body.nil?

        http = Net::HTTP.new(uri.host, uri.port)
        http.use_ssl = (uri.scheme == "https")
        http.request(req)
      end

      private

      def build_uri(path, query)
        uri = URI.join(@host, path)
        uri.query = URI.encode_www_form(query) if query && !query.empty?
        uri
      end
    end
  end
end
