# frozen_string_literal: true
module SamsonSlackWebhooks
  class SlackWebhooksService
    def deliver_message_via_webhook(webhook:, message:)
      payload = {
        text: message,
        username: 'Samson',
        icon_url: "https://github.com/zendesk/samson/blob/master/app/assets/images/favicons/32x32_light.png?raw=true"
      }
      payload[:channel] = webhook.channel if webhook.channel?

      begin
        response = Faraday.post(webhook.webhook_url, payload: payload.to_json)
        if response.status >= 300
          raise "Error: channel #{webhook.channel.inspect} #{response.status} #{response.body.to_s[0..100]}"
        end
      rescue Faraday::ClientError, Faraday::ConnectionFailed, RuntimeError => e
        Samson::ErrorNotifier.notify(
          e,
          webhook_id: webhook.id,
          channel: webhook.channel,
          url: webhook.stage&.url
        )
        Rails.logger.error("Could not deliver slack message to webhook #{webhook.id}: #{e.message}")
      end
    end
  end
end
