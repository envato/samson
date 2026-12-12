# frozen_string_literal: true
class RemoveKubernetesRollbackFromDeploys < ActiveRecord::Migration[8.1]
  def change
    remove_column :deploys, :kubernetes_rollback, :boolean, default: true, null: false
  end
end
