# frozen_string_literal: true
require "test_helper"

Resp = Struct.new(:code, :body)

class ResponseTest < Minitest::Test
  def parse(code, body)
    Qiscus::Omnichannel::Response.parse(Resp.new(code.to_s, body))
  end

  def test_parses_2xx_json
    assert_equal({ "a" => 1 }, parse(200, '{"a":1}'))
  end

  def test_blank_body_returns_empty_hash
    assert_equal({}, parse(200, ""))
  end

  def test_invalid_json_returns_empty_hash
    assert_equal({}, parse(200, "not json"))
  end

  def test_401_raises_unauthenticated_with_context
    err = assert_raises(Qiscus::Omnichannel::Error::Unauthenticated) { parse(401, "nope") }
    assert_equal 401, err.status
    assert_equal "nope", err.body
    assert_kind_of Qiscus::Omnichannel::Error::ClientError, err
  end

  def test_404_raises_not_found
    assert_raises(Qiscus::Omnichannel::Error::NotFound) { parse(404, "{}") }
  end

  def test_500_raises_server_error
    err = assert_raises(Qiscus::Omnichannel::Error::ServerError) { parse(503, "boom") }
    assert_equal 503, err.status
  end

  def test_unmapped_4xx_raises_generic_client_error
    assert_raises(Qiscus::Omnichannel::Error::ClientError) { parse(418, "teapot") }
  end
end
