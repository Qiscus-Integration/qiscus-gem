# frozen_string_literal: true
require "test_helper"

class LoginTest < Minitest::Test
  def client
    Qiscus::Omnichannel::Client.new(app_code: "ac", app_secret: "sec")
  end

  def test_login_admin_returns_full_body
    stub_request(:post, "https://multichannel-api.qiscus.com/api/v1/auth")
      .with(body: '{"email":"a@b.com","password":"pw"}')
      .to_return(status: 200, body: '{"data":{"long_lived_token":"LLT","user":{"authentication_token":"AT"}}}')

    body = client.login_admin("a@b.com", "pw")
    assert_equal "LLT", body.dig("data", "long_lived_token")
    assert_equal "AT", body.dig("data", "user", "authentication_token")
  end
end
