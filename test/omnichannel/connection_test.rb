# frozen_string_literal: true
require "test_helper"

class ConnectionTest < Minitest::Test
  def conn
    Qiscus::Omnichannel::Connection.new("https://multichannel-api.qiscus.com")
  end

  def test_get_sends_headers_and_query
    stub = stub_request(:get, "https://multichannel-api.qiscus.com/api/v2/ping")
           .with(query: { "page" => "1" }, headers: { "X-Token" => "abc", "Content-Type" => "application/json" })
           .to_return(status: 200, body: '{"ok":true}')

    res = conn.request(:get, "/api/v2/ping", headers: { "X-Token" => "abc" }, query: { page: 1 })

    assert_equal "200", res.code
    assert_equal '{"ok":true}', res.body
    assert_requested(stub)
  end

  def test_post_sends_json_body
    stub = stub_request(:post, "https://multichannel-api.qiscus.com/api/v2/thing")
           .with(body: '{"a":1}', headers: { "Content-Type" => "application/json" })
           .to_return(status: 201, body: "{}")

    res = conn.request(:post, "/api/v2/thing", body: { a: 1 })

    assert_equal "201", res.code
    assert_requested(stub)
  end
end
