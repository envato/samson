# frozen_string_literal: true
class PrivatizeAllVaultSecrets < ActiveRecord::Migration[5.0]
  # Does nothing: it only rewrote secrets stored in HashiCorp Vault, which Samson no longer supports.
  def change
  end
end
