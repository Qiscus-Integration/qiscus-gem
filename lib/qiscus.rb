# frozen_string_literal: true
require "qiscus/version"
require "qiscus/addon"

module Qiscus
  module Omnichannel
  end
end

require "qiscus/omnichannel/error"
require "qiscus/omnichannel/response"
require "qiscus/omnichannel/configuration"
require "qiscus/omnichannel/connection"
require "qiscus/omnichannel/resource"
require "qiscus/omnichannel/resources/room"
require "qiscus/omnichannel/resources/bot"
require "qiscus/omnichannel/resources/agent"
require "qiscus/omnichannel/resources/broadcast"
require "qiscus/omnichannel/resources/whatsapp"
require "qiscus/omnichannel/resources/sdk"
require "qiscus/omnichannel/resources/comment"
require "qiscus/omnichannel/resources/contact"
require "qiscus/omnichannel/resources/config"
require "qiscus/omnichannel/resources/channel"
require "qiscus/omnichannel/resources/helper"
require "qiscus/omnichannel/client"

module Qiscus
  module Omnichannel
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
