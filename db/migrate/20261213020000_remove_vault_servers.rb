# frozen_string_literal: true

class RemoveVaultServers < ActiveRecord::Migration[8.1]
  def change
    remove_column :deploy_groups, :vault_server_id, :integer

    drop_table :vault_servers, id: :serial do |t|
      t.string :name, null: false
      t.string :address, null: false
      t.string :encrypted_token, null: false
      t.string :encrypted_token_iv, null: false
      t.string :encryption_key_sha, null: false
      t.boolean :tls_verify, default: false, null: false
      t.text :ca_cert
      t.datetime :created_at, precision: nil, null: false
      t.datetime :updated_at, precision: nil, null: false
      t.boolean :versioned_kv, default: false, null: false
      t.boolean :preferred_reader, default: false, null: false
      t.index :name, unique: true
    end
  end
end
