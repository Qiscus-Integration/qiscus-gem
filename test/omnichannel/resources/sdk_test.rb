# frozen_string_literal: true
require "test_helper"

class SdkTest < Minitest::Test
  def client
    Qiscus::Omnichannel::Client.new(app_code: "ac", app_secret: "sec")
  end

  def test_upload_from_url_returns_file_url
    stub_request(:post, "https://api.qiscus.com/api/v2/sdk/upload_url")
      .with(headers: { "QISCUS_SDK_APP_SECRET" => "sec", "QISCUS_SDK_APP_ID" => "ac" })
      .to_return(status: 200, body: '{"results":{"file":{"url":"https://cdn/x.png"}}}')

    assert_equal "https://cdn/x.png", client.sdk.upload_from_url("https://src/x.png")
  end

  def test_upload_from_url_nil_when_missing
    stub_request(:post, "https://api.qiscus.com/api/v2/sdk/upload_url")
      .to_return(status: 200, body: "{}")

    assert_nil client.sdk.upload_from_url("https://src/x.png")
  end
end
