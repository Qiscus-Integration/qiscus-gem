# frozen_string_literal: true
require "test_helper"

class WhatsappTest < Minitest::Test
  def client
    Qiscus::Omnichannel::Client.new(app_code: "ac", app_secret: "sec")
  end

  def test_send_text_builds_text_payload
    stub = stub_request(:post, "https://multichannel-api.qiscus.com/whatsapp/v1/ac/77/messages")
           .with(body: '{"recipient_type":"individual","to":"628","type":"text","text":{"body":"hi"}}')
           .to_return(status: 200, body: "{}")

    client.whatsapp.send_text("628", "hi", 77)
    assert_requested(stub)
  end

  def test_send_message_passes_payload_through
    stub = stub_request(:post, "https://multichannel-api.qiscus.com/whatsapp/v1/ac/77/messages")
           .with(body: '{"type":"image"}')
           .to_return(status: 200, body: "{}")

    client.whatsapp.send_message({ type: "image" }, 77)
    assert_requested(stub)
  end
end
