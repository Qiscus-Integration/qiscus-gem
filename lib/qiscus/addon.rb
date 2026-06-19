# frozen_string_literal: true
module Qiscus
  # Configuration for the addon scaffolding (generator + generated app code).
  # Pure Ruby — no Rails dependency, so requiring "qiscus" stays zero-dep.
  module Addon
    class Configuration
      attr_accessor :jwt_secret, :base_url

      DEFAULT_BASE_URL = "https://multichannel-api.qiscus.com"

      def initialize
        @jwt_secret = nil
        @base_url = DEFAULT_BASE_URL
      end
    end

    class << self
      def config
        @config ||= Configuration.new
      end

      def configure
        yield config
      end

      def reset_config!
        @config = Configuration.new
      end
    end
  end
end
