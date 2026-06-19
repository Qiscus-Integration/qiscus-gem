# frozen_string_literal: true
require "test_helper"

class RoomTest < Minitest::Test
  def client
    Qiscus::Omnichannel::Client.new(app_code: "ac", app_secret: "sec", admin_token: "tok")
  end

  def test_tag_posts_tag_body
    stub = stub_request(:post, "https://multichannel-api.qiscus.com/api/v2/room_tags/42")
           .with(body: '{"tag":"vip"}')
           .to_return(status: 200, body: '{"data":{}}')

    client.room.tag(42, "vip")
    assert_requested(stub)
  end

  def test_resolved_includes_notes_when_present
    stub = stub_request(:post, "https://multichannel-api.qiscus.com/api/v1/admin/service/mark_as_resolved")
           .with(body: '{"room_id":7,"last_comment_id":0,"notes":"done"}')
           .to_return(status: 200, body: "{}")

    client.room.resolved(7, "done")
    assert_requested(stub)
  end

  def test_customer_returns_nested_customer_room
    stub_request(:get, "https://multichannel-api.qiscus.com/api/v2/customer_rooms/7")
      .to_return(status: 200, body: '{"data":{"customer_room":{"id":7}}}')

    assert_equal({ "id" => 7 }, client.room.customer(7))
  end

  def test_error_raises
    stub_request(:post, "https://multichannel-api.qiscus.com/api/v2/room_tags/1")
      .to_return(status: 401, body: "no")
    assert_raises(Qiscus::Omnichannel::Error::Unauthenticated) { client.room.tag(1, "x") }
  end

  def test_client_factory_is_memoized
    c = client
    assert_same c.room, c.room
    assert_kind_of Qiscus::Omnichannel::Room, c.room
  end
end
