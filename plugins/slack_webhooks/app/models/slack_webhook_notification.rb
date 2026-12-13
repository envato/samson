# frozen_string_literal: true
class SlackWebhookNotification
  def initialize(deploy, webhooks)
    @deploy = deploy
    @stage = deploy.stage
    @project = @stage.project
    @user = @deploy.user
    @webhooks = webhooks
  end

  # Posts the deploy's current status and a summary of its commits and pull requests to each webhook.
  # A webhook that returns an error status or can't be connected to is logged and reported, and delivery continues to
  # the others.
  def deliver
    message = deploy_callback_content
    @webhooks.each do |webhook|
      SamsonSlackWebhooks::SlackWebhooksService.new.deliver_message_via_webhook(webhook: webhook, message: message)
    end
  end

  private

  def deploy_callback_content
    subject = "[#{@project.name}] #{@deploy.summary}"
    lookup_context = ActionView::LookupContext.new([File.expand_path('../views/samson_slack_webhooks', __dir__)])
    view = ActionView::Base.with_empty_template_cache.new(lookup_context, {}, nil)
    show_prs = @deploy.pending? || @deploy.running?
    status_emoji =
      case @deploy.status
      when 'pending' then ':stopwatch:'
      when 'running' then ':truck::dash:'
      when 'errored', 'failed', 'cancelled' then ':x:'
      when 'succeeded' then ':white_check_mark:'
      else ''
      end
    locals = {
      deploy: @deploy,
      status_emoji: status_emoji,
      changeset: @deploy.changeset,
      subject: subject,
      show_prs: show_prs
    }
    view.render(template: 'notification', locals: locals).chomp
  end
end
