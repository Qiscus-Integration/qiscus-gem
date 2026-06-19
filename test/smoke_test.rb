# frozen_string_literal: true
require "test_helper"

class SmokeTest < Minitest::Test
  def test_version_present
    refute_nil Qiscus::VERSION
  end

  def test_namespace_defined
    assert Qiscus::Omnichannel
  end
end
