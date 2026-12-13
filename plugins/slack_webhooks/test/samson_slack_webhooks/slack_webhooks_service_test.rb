# frozen_string_literal: true
require_relative '../test_helper'

SingleCov.covered!

describe SamsonSlackWebhooks::SlackWebhooksService do
  let(:deploy) { deploys(:succeeded_test) }
  let(:service) { SamsonSlackWebhooks::SlackWebhooksService.new }

  describe "#deliver_message_via_webhook" do
    let(:webhook) { SlackWebhook.new(webhook_url: 'http://foo.com') }
    let(:icon) do
      "\"icon_url\":" \
      "\"https://github.com/zendesk/samson/blob/master/app/assets/images/favicons/32x32_light.png?raw=true\""
    end

    it "sends a message" do
      request = stub_request(:post, "http://foo.com").
        with(body: {"payload" => "{\"text\":\"Hey\",\"username\":\"Samson\",#{icon}}"})
      service.deliver_message_via_webhook(webhook: webhook, message: "Hey")
      assert_requested request
    end

    it "sends on a given channel" do
      webhook.channel = "foobar"
      request = stub_request(:post, "http://foo.com").
        with(body: {"payload" => "{\"text\":\"Hey\",\"username\":\"Samson\",#{icon},\"channel\":\"foobar\"}"})
      service.deliver_message_via_webhook(webhook: webhook, message: "Hey")
      assert_requested request
    end

    it "reports errors silently so multiple channels can be sent to in a row" do
      request = stub_request(:post, "http://foo.com").to_timeout
      Samson::ErrorNotifier.expects(:notify)
      Rails.logger.expects(:error)
      service.deliver_message_via_webhook(webhook: webhook, message: "Hey")
      assert_requested request
    end

    it "reports 404s from misconfigurations or missing channels" do
      request = stub_request(:post, "http://foo.com").to_return(status: 404, body: "Oops")
      Samson::ErrorNotifier.expects(:notify)
      Rails.logger.expects(:error)
      service.deliver_message_via_webhook(webhook: webhook, message: "Hey")
      assert_requested request
    end
  end
end
