# frozen_string_literal: true
require "test_helper"

class BotTest < Minitest::Test
  def client
    Qiscus::Omnichannel::Client.new(app_code: "ac", app_secret: "sec")
  end

  def test_send_message_posts_admin_email_with_bot_auth
    stub = stub_request(:post, "https://multichannel-api.qiscus.com/ac/bot")
           .with(
             body: '{"sender_email":"ac_admin@qismo.com","message":"hi","type":"text","room_id":9}',
             headers: { "authorization" => "sec", "QISCUS_SDK_SECRET" => "sec" }
           )
           .to_return(status: 200, body: "{}")

    client.bot.send_message("hi", 9)
    assert_requested(stub)
  end

  def test_assign_division
    stub = stub_request(:post, "https://multichannel-api.qiscus.com/ac/bot/9/hand_over_to_role")
           .with(body: '{"role":"sales"}')
           .to_return(status: 200, body: "{}")

    client.bot.assign_division("sales", 9)
    assert_requested(stub)
  end

  def test_send_interactive_posts_payload_with_default_headers
    stub = stub_request(:post, "https://multichannel-api.qiscus.com/whatsapp/v1/ac/ch1/messages")
           .with(body: '{"type":"interactive"}',
                 headers: { "Qiscus-App-Id" => "ac", "Qiscus-Secret-Key" => "sec" })
           .to_return(status: 200, body: "{}")

    client.bot.send_interactive("ch1", { type: "interactive" })
    assert_requested(stub)
  end
end
