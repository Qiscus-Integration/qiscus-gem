# frozen_string_literal: true
require "test_helper"

class CommentTest < Minitest::Test
  def client
    Qiscus::Omnichannel::Client.new(app_code: "ac", app_secret: "sec")
  end

  def test_load_by_room_paginates_until_short_page
    full = { "results" => { "comments" => Array.new(20) { { "id" => 1 } } } }.to_json
    tail = { "results" => { "comments" => [{ "id" => 2 }] } }.to_json

    stub_request(:get, "https://api.qiscus.com/api/v2.1/rest/load_comments")
      .with(query: { room_id: 5, page: 1 }, headers: { "QISCUS-SDK-SECRET" => "sec", "QISCUS-SDK-APP-ID" => "ac" })
      .to_return(status: 200, body: full)
    stub_request(:get, "https://api.qiscus.com/api/v2.1/rest/load_comments")
      .with(query: { room_id: 5, page: 2 })
      .to_return(status: 200, body: tail)

    assert_equal 21, client.comment.load_by_room(5).size
  end
end
