# frozen_string_literal: true
require "test_helper"

class BroadcastTest < Minitest::Test
  def client
    Qiscus::Omnichannel::Client.new(app_code: "ac", app_secret: "sec")
  end

  def test_send_client_broadcast_returns_data_and_omits_blank_variables
    stub_request(:post, "https://multichannel-api.qiscus.com/api/v3/admin/broadcast/client")
      .with(body: { channel_id: 1, template_name: "t", namespace: "ns", language: "id", phone_number: "628" }.to_json)
      .to_return(status: 200, body: '{"data":{"id":99}}')

    assert_equal({ "id" => 99 }, client.broadcast.send_client_broadcast("628", 1, "t", "ns", "id"))
  end

  def test_list_templates_paginates
    stub_request(:get, "https://multichannel-api.qiscus.com/api/v2/admin/hsm")
      .with(query: { page: 1, limit: 50, approved: true })
      .to_return(status: 200, body: '{"data":{"hsm_templates":[{"id":"a"}]},"meta":{"total_page":1}}')

    assert_equal [{ "id" => "a" }], client.broadcast.list_templates
  end
end
