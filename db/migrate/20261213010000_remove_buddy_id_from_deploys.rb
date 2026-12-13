# frozen_string_literal: true

class RemoveBuddyIdFromDeploys < ActiveRecord::Migration[8.1]
  def change
    remove_column :deploys, :buddy_id, :integer
  end
end
