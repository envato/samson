# frozen_string_literal: true
class Webhook < ActiveRecord::Base
  has_soft_deletion default_scope: true
  include SoftDeleteWithDestroy

  validates :branch, uniqueness: {
    scope: [:stage_id],
    conditions: -> { where("deleted_at IS NULL") },
    message: "one webhook per (stage, branch) combination.",
    case_sensitive: false
  }

  belongs_to :project, inverse_of: :webhooks
  belongs_to :stage, inverse_of: :webhooks

  scope :active, -> { where(disabled: false) }

  def self.for_branch(branch)
    where(branch: ['', branch])
  end

  def self.for_source(service_type, service_name)
    where(source: ['any', "any_#{service_type}", service_name])
  end

  def self.source_matches?(release_source, service_type, service_name)
    ['any', "any_#{service_type}", service_name].include?(release_source)
  end
end
Samson::Hooks.load_decorators(Webhook)
