# frozen_string_literal: true
require "test_helper"

class AgentTest < Minitest::Test
  def client
    Qiscus::Omnichannel::Client.new(app_code: "ac", app_secret: "sec", admin_token: "tok")
  end

  def test_all_paginates_and_flattens
    stub_request(:get, "https://multichannel-api.qiscus.com/api/v2/admin/agents")
      .with(query: { page: 1, limit: 20 })
      .to_return(status: 200, body: '{"data":{"agents":[{"id":1}]},"meta":{"total_count":21}}')
    stub_request(:get, "https://multichannel-api.qiscus.com/api/v2/admin/agents")
      .with(query: { page: 2, limit: 20 })
      .to_return(status: 200, body: '{"data":{"agents":[{"id":2}]},"meta":{"total_count":21}}')

    assert_equal [{ "id" => 1 }, { "id" => 2 }], client.agent.all
  end

  def test_available_uses_admin_mode_and_returns_agents
    stub_request(:get, "https://multichannel-api.qiscus.com/api/v2/admin/service/available_agents")
      .with(query: { room_id: 5, is_available_in_room: false },
            headers: { "authorization" => "tok" })
      .to_return(status: 200, body: '{"data":{"agents":[{"id":3}]}}')

    assert_equal [{ "id" => 3 }], client.agent.available(5)
  end

  def test_available_returns_empty_array_when_agents_absent
    stub_request(:get, "https://multichannel-api.qiscus.com/api/v2/admin/service/available_agents")
      .with(query: { room_id: 5, is_available_in_room: false })
      .to_return(status: 200, body: "{}")

    assert_equal [], client.agent.available(5)
  end
end
