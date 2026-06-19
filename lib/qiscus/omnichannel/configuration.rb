# frozen_string_literal: true
module Qiscus
  module Omnichannel
    class NullLogger
      def debug(*) = nil
      def info(*) = nil
      def warn(*) = nil
      def error(*) = nil
    end

    class Configuration
      attr_accessor :base_url, :sdk_url, :logger

      DEFAULT_BASE_URL = "https://multichannel-api.qiscus.com"
      DEFAULT_SDK_URL  = "https://api.qiscus.com"

      def initialize
        @base_url = DEFAULT_BASE_URL
        @sdk_url  = DEFAULT_SDK_URL
        @logger   = NullLogger.new
      end
    end
  end
end
