# frozen_string_literal: true
require "test_helper"

class AddonTest < Minitest::Test
  def teardown
    Qiscus::Addon.reset_config!
  end

  def test_default_base_url
    assert_equal "https://multichannel-api.qiscus.com", Qiscus::Addon.config.base_url
  end

  def test_jwt_secret_defaults_nil
    assert_nil Qiscus::Addon.config.jwt_secret
  end

  def test_configure_overrides
    Qiscus::Addon.configure do |c|
      c.jwt_secret = "shhh"
      c.base_url = "https://example.test"
    end
    assert_equal "shhh", Qiscus::Addon.config.jwt_secret
    assert_equal "https://example.test", Qiscus::Addon.config.base_url
  end

  def test_reset
    Qiscus::Addon.configure { |c| c.jwt_secret = "x" }
    Qiscus::Addon.reset_config!
    assert_nil Qiscus::Addon.config.jwt_secret
  end
end
