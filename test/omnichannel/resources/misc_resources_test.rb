# frozen_string_literal: true
require "test_helper"

class MiscResourcesTest < Minitest::Test
  def client
    Qiscus::Omnichannel::Client.new(app_code: "ac", app_secret: "sec", admin_token: "tok")
  end

  def test_contact_set_properties
    stub = stub_request(:post, "https://multichannel-api.qiscus.com/api/v2/contacts/properties/12")
           .with(body: '{"label":"tier","value":"gold"}')
           .to_return(status: 200, body: "{}")
    client.contact.set_properties(12, "tier", "gold")
    assert_requested(stub)
  end

  def test_config_set_webhook_uses_admin_mode
    stub = stub_request(:post, "https://multichannel-api.qiscus.com/api/v2/app/config/new_session_webhook")
           .with(body: '{"enabled":true,"url":"https://cb"}', headers: { "authorization" => "tok" })
           .to_return(status: 200, body: "{}")
    client.config.set_webhook_new_session("https://cb", true)
    assert_requested(stub)
  end

  def test_channel_wa_channels_returns_array
    stub_request(:get, "https://multichannel-api.qiscus.com/api/v2/channels")
      .to_return(status: 200, body: '{"data":{"wa_channels":[{"id":3}]}}')
    assert_equal [{ "id" => 3 }], client.channel.wa_channels
    # and lookup
    stub_request(:get, "https://multichannel-api.qiscus.com/api/v2/channels")
      .to_return(status: 200, body: '{"data":{"wa_channels":[{"id":3}]}}')
    assert_equal({ "id" => 3 }, client.channel.wa_channel(3))
  end

  def test_helper_additional_info_to_hash
    button = { "additional_info" => [{ "key" => "a", "value" => 1 }, { "key" => "b", "value" => 2 }] }
    assert_equal({ "a" => 1, "b" => 2 }, client.helper.additional_info_from(button))
    assert_nil client.helper.additional_info_from({})
  end
end
