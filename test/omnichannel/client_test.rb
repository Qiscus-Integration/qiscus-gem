# frozen_string_literal: true
require "test_helper"

class ClientTest < Minitest::Test
  def client
    Qiscus::Omnichannel::Client.new(app_code: "appcode", app_secret: "secret", admin_token: "admintoken")
  end

  def test_get_uses_default_headers_and_parses
    stub = stub_request(:get, "https://multichannel-api.qiscus.com/api/v2/ping")
           .with(headers: { "Qiscus-App-Id" => "appcode", "Qiscus-Secret-Key" => "secret" })
           .to_return(status: 200, body: '{"ok":true}')

    assert_equal({ "ok" => true }, client.get("/api/v2/ping"))
    assert_requested(stub)
  end

  def test_admin_mode_uses_authorization_header
    stub = stub_request(:post, "https://multichannel-api.qiscus.com/api/v2/admin/thing")
           .with(headers: { "Qiscus-App-Id" => "appcode", "authorization" => "admintoken" }, body: '{"x":1}')
           .to_return(status: 200, body: "{}")

    client.post("/api/v2/admin/thing", body: { x: 1 }, mode: :admin)
    assert_requested(stub)
  end

  def test_sdk_mode_hits_sdk_host
    stub = stub_request(:get, "https://api.qiscus.com/api/v2/x")
           .with(headers: { "QISCUS-SDK-SECRET" => "secret", "QISCUS-SDK-APP-ID" => "appcode" })
           .to_return(status: 200, body: "{}")

    client.get("/api/v2/x", mode: :sdk)
    assert_requested(stub)
  end

  def test_error_status_raises
    stub_request(:get, "https://multichannel-api.qiscus.com/api/v2/boom").to_return(status: 404, body: "no")
    assert_raises(Qiscus::Omnichannel::Error::NotFound) { client.get("/api/v2/boom") }
  end
end
