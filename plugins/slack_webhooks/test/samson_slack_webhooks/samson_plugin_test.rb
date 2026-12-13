# frozen_string_literal: true
require_relative '../test_helper'

SingleCov.covered!

describe SamsonSlackWebhooks do
  let(:deploy) { deploys(:succeeded_test) }
  let(:stage) { deploy.stage }
  let!(:webhook) do
    stage.slack_webhooks.build(
      before_deploy: true,
      on_deploy_success: true,
      on_deploy_failure: true
    )
  end

  describe :before_deploy do
    it "sends notification on before hook" do
      SlackWebhookNotification.any_instance.expects(:deliver).with
      Samson::Hooks.fire(:before_deploy, deploy, stub(output: nil))
    end

    it "does not send notifications when disabled" do
      webhook.before_deploy = false
      SlackWebhookNotification.any_instance.expects(:deliver).never
      Samson::Hooks.fire(:before_deploy, deploy, stub(output: nil))
    end
  end

  describe :after_deploy do
    it "sends notification on after hook" do
      SlackWebhookNotification.any_instance.expects(:deliver).with
      Samson::Hooks.fire(:after_deploy, deploy, stub(output: nil))
    end

    it "does not send notifications when disabled" do
      webhook.on_deploy_success = false
      webhook.on_deploy_failure = false
      SlackWebhookNotification.any_instance.expects(:deliver).never
      Samson::Hooks.fire(:after_deploy, deploy, stub(output: nil))
    end
  end

  describe :stage_clone do
    it "copies all attributes except id" do
      stage.slack_webhooks = [SlackWebhook.new(webhook_url: 'http://example.com', on_deploy_success: true)]
      new_stage = Stage.new
      Samson::Hooks.fire(:stage_clone, stage, new_stage)
      new_stage.slack_webhooks.map(&:attributes).must_equal [{
        "id" => nil,
        "webhook_url" => "http://example.com",
        "channel" => nil,
        "stage_id" => nil,
        "created_at" => nil,
        "updated_at" => nil,
        "before_deploy" => false,
        "on_deploy_success" => true,
        "on_deploy_failure" => false,
      }]
    end
  end

  describe :stage_permitted_params do
    it "includes our params" do
      Samson::Hooks.fire(:stage_permitted_params).must_include(
        slack_webhooks_attributes: [
          :id, :_destroy,
          :webhook_url, :channel,
          :before_deploy, :on_deploy_success, :on_deploy_failure
        ]
      )
    end
  end
end
