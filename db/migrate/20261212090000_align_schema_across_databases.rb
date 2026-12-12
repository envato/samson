# frozen_string_literal: true

# Brings any existing database to the schema in db/schema.rb: drops what removed plugins left behind, and adds
# constraints and indexes that only some databases have. Each step checks the current state first, so it runs on
# databases created from any earlier migration history.
class AlignSchemaAcrossDatabases < ActiveRecord::Migration[8.1]
  # Tables that only removed plugins used.
  PLUGIN_TABLES = [
    :datadog_monitor_queries,
    :deploy_response_urls,
    :flowdock_flows,
    :jenkins_jobs,
    :kubernetes_cluster_deploy_groups,
    :kubernetes_clusters,
    :kubernetes_deploy_group_roles,
    :kubernetes_namespaces,
    :kubernetes_release_docs,
    :kubernetes_releases,
    :kubernetes_roles,
    :kubernetes_stage_roles,
    :kubernetes_usage_limits,
    :new_relic_applications,
    :rollbar_dashboards_settings,
    :rollbar_webhooks,
    :slack_identifiers
  ].freeze

  # Columns, by table, that only removed plugins used.
  PLUGIN_COLUMNS = {
    deploys: [
      :kubernetes,
      :kubernetes_ignore_kritis_vulnerabilities,
      :kubernetes_reuse_build,
      :triggering_deploy_id
    ],
    projects: [
      :build_with_gcb,
      :jenkins_status_checker,
      :jira_issue_prefix,
      :kubernetes_namespace_id,
      :kubernetes_rollout_timeout,
      :show_gcr_vulnerabilities
    ],
    stages: [
      :aws_sts_iam_role_arn,
      :aws_sts_iam_role_session_duration,
      :block_on_gcr_vulnerabilities,
      :comment_on_zendesk_tickets,
      :datadog_tags,
      :jenkins_job_names,
      :jira_transition_id,
      :kubernetes,
      :kubernetes_hide_error_logs,
      :kubernetes_sample_logs_on_success,
      :next_stage_ids,
      :notify_airbrake,
      :notify_assertible,
      :prerequisite_stage_ids
    ]
  }.freeze

  # Foreign key indexes, by table, that some databases have under a generated name instead of the Rails one.
  OAUTH_APPLICATION_INDEXES = {
    oauth_access_grants: "fk_rails_b4b53e07b8",
    oauth_access_tokens: "fk_rails_732cb83ab7"
  }.freeze

  def up
    PLUGIN_TABLES.each { |table| drop_table table, if_exists: true }

    # Dropping a column also drops its indexes and foreign keys.
    PLUGIN_COLUMNS.each do |table, columns|
      existing = columns.select { |column| column_exists?(table, column) }
      remove_columns table, *existing if existing.any?
    end

    change_column_null :users, :name, false
    change_table :builds, bulk: true do |t|
      t.change_null :git_sha, false
      t.change_null :git_ref, false
    end

    change_column :projects, :owner, :string, limit: nil
    change_column :stages, :static_emails_on_automated_deploy_failure, :string, limit: nil

    OAUTH_APPLICATION_INDEXES.each do |table, generated_name|
      if index_name_exists?(table, generated_name)
        rename_index table, generated_name, "index_#{table}_on_application_id"
      else
        add_index table, :application_id, if_not_exists: true
      end
    end
  end

  def down
    raise ActiveRecord::IrreversibleMigration
  end
end
