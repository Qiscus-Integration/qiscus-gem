# frozen_string_literal: true
require "test_helper"

class ConfigurationTest < Minitest::Test
  def teardown
    Qiscus::Omnichannel.reset_config!
  end

  def test_defaults
    assert_equal "https://multichannel-api.qiscus.com", Qiscus::Omnichannel.config.base_url
    assert_equal "https://api.qiscus.com", Qiscus::Omnichannel.config.sdk_url
  end

  def test_configure_overrides
    Qiscus::Omnichannel.configure { |c| c.base_url = "https://example.test" }
    assert_equal "https://example.test", Qiscus::Omnichannel.config.base_url
  end

  def test_default_logger_is_noop
    # Must respond to standard levels and not raise / not print.
    logger = Qiscus::Omnichannel.config.logger
    assert_silent do
      logger.debug("x")
      logger.info("x")
      logger.warn("x")
      logger.error("x")
    end
  end
end
