# frozen_string_literal: true

class RemoveBuddyOptionsFromSlackWebhooks < ActiveRecord::Migration[8.1]
  def up
    # webhooks that only delivered buddy requests have no delivery time left and would fail validation
    execute <<~SQL
      DELETE FROM slack_webhooks
      WHERE NOT (before_deploy OR on_deploy_success OR on_deploy_failure)
    SQL
    remove_column :slack_webhooks, :buddy_box
    remove_column :slack_webhooks, :buddy_request
  end

  # restores the columns only; the webhooks deleted by up are not restored
  def down
    add_column :slack_webhooks, :buddy_box, :boolean, default: false, null: false
    add_column :slack_webhooks, :buddy_request, :boolean, default: false, null: false
  end
end
