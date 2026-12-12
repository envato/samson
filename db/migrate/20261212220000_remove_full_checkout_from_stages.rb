# frozen_string_literal: true

class RemoveFullCheckoutFromStages < ActiveRecord::Migration[8.1]
  def change
    remove_column :stages, :full_checkout, :boolean, default: false, null: false
  end
end
