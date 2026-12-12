# This file is auto-generated from the current state of the database. Instead
# of editing this file, please use the migrations feature of Active Record to
# incrementally modify your database, and then regenerate this schema definition.
#
# This file is the source Rails uses to define your schema when running `bin/rails
# db:schema:load`. When creating a new database, `bin/rails db:schema:load` tends to
# be faster and is potentially less error prone than running all of your
# migrations from scratch. Old migrations may fail to apply correctly if those
# migrations use external dependencies or application code.
#
# It's strongly recommended that you check this file into your version control system.

ActiveRecord::Schema[8.1].define(version: 2026_12_12_090000) do
  # These are extensions that must be enabled in order to support this database
  enable_extension "pg_catalog.plpgsql"

  create_table "audits", force: :cascade do |t|
    t.integer "auditable_id", null: false
    t.string "auditable_type", null: false
    t.integer "associated_id"
    t.string "associated_type"
    t.integer "user_id"
    t.string "user_type"
    t.string "username"
    t.string "action", null: false
    t.text "audited_changes"
    t.integer "version", default: 0, null: false
    t.string "comment"
    t.string "remote_address"
    t.string "request_uuid"
    t.datetime "created_at", precision: nil, null: false
    t.index ["associated_id", "associated_type"], name: "associated_index"
    t.index ["auditable_id", "auditable_type"], name: "auditable_index"
    t.index ["created_at"], name: "index_audits_on_created_at"
    t.index ["request_uuid"], name: "index_audits_on_request_uuid"
    t.index ["user_id", "user_type"], name: "user_index"
  end

  create_table "builds", id: :serial, force: :cascade do |t|
    t.integer "project_id", null: false
    t.string "git_sha", limit: 128, null: false
    t.string "git_ref", null: false
    t.string "docker_tag"
    t.datetime "created_at", precision: nil
    t.datetime "updated_at", precision: nil
    t.string "docker_repo_digest"
    t.integer "docker_build_job_id"
    t.string "name"
    t.string "description", limit: 1024
    t.integer "created_by"
    t.integer "number"
    t.datetime "started_at", precision: nil
    t.datetime "finished_at", precision: nil
    t.string "external_url"
    t.string "dockerfile", default: "Dockerfile"
    t.string "external_status"
    t.string "image_name"
    t.index ["created_by"], name: "index_builds_on_created_by"
    t.index ["git_sha", "dockerfile", "external_url"], name: "index_builds_on_git_sha_and_dockerfile_and_external_url", unique: true
    t.index ["git_sha", "image_name", "external_url"], name: "index_builds_on_git_sha_and_image_name_and_external_url", unique: true
    t.index ["project_id"], name: "index_builds_on_project_id"
  end

  create_table "commands", id: :serial, force: :cascade do |t|
    t.text "command"
    t.datetime "created_at", precision: nil
    t.datetime "updated_at", precision: nil
    t.integer "project_id"
  end

  create_table "csv_exports", id: :serial, force: :cascade do |t|
    t.integer "user_id", null: false
    t.datetime "created_at", precision: nil, null: false
    t.datetime "updated_at", precision: nil, null: false
    t.text "filters"
    t.string "status", default: "pending", null: false
  end

  create_table "deploy_builds", force: :cascade do |t|
    t.bigint "build_id", null: false
    t.bigint "deploy_id", null: false
    t.datetime "created_at", precision: nil, null: false
    t.datetime "updated_at", precision: nil, null: false
    t.index ["build_id"], name: "index_deploy_builds_on_build_id"
    t.index ["deploy_id"], name: "index_deploy_builds_on_deploy_id"
  end

  create_table "deploy_groups", id: :serial, force: :cascade do |t|
    t.string "name", null: false
    t.integer "environment_id", null: false
    t.datetime "deleted_at", precision: nil
    t.datetime "created_at", precision: nil, null: false
    t.datetime "updated_at", precision: nil, null: false
    t.string "env_value", null: false
    t.string "permalink", null: false
    t.integer "vault_server_id"
    t.string "name_sortable", null: false
    t.index ["environment_id"], name: "index_deploy_groups_on_environment_id"
    t.index ["permalink"], name: "index_deploy_groups_on_permalink", unique: true
  end

  create_table "deploy_groups_stages", id: false, force: :cascade do |t|
    t.integer "deploy_group_id"
    t.integer "stage_id"
    t.index ["deploy_group_id"], name: "index_deploy_groups_stages_on_deploy_group_id"
    t.index ["stage_id"], name: "index_deploy_groups_stages_on_stage_id"
  end

  create_table "deploys", id: :serial, force: :cascade do |t|
    t.integer "stage_id", null: false
    t.integer "job_id", null: false
    t.string "reference", null: false
    t.datetime "created_at", precision: nil
    t.datetime "updated_at", precision: nil
    t.integer "buddy_id"
    t.datetime "started_at", precision: nil
    t.datetime "deleted_at", precision: nil
    t.boolean "release", default: false, null: false
    t.integer "project_id", null: false
    t.text "env_state"
    t.boolean "redeploy_previous_when_failed", default: false, null: false
    t.index ["deleted_at"], name: "index_deploys_on_deleted_at"
    t.index ["job_id", "deleted_at"], name: "index_deploys_on_job_id_and_deleted_at"
    t.index ["project_id", "deleted_at"], name: "index_deploys_on_project_id_and_deleted_at"
    t.index ["stage_id", "deleted_at"], name: "index_deploys_on_stage_id_and_deleted_at"
  end

  create_table "environment_variable_groups", id: :serial, force: :cascade do |t|
    t.string "name", null: false
    t.text "comment"
    t.string "owners"
    t.string "external_url"
    t.index ["name"], name: "index_environment_variable_groups_on_name", unique: true
  end

  create_table "environment_variables", id: :serial, force: :cascade do |t|
    t.string "name", null: false
    t.string "value", limit: 2048, null: false
    t.integer "parent_id", null: false
    t.string "parent_type", null: false
    t.integer "scope_id"
    t.string "scope_type"
    t.index ["parent_id", "parent_type", "name", "scope_type", "scope_id"], name: "environment_variables_unique_scope", unique: true
  end

  create_table "environments", id: :serial, force: :cascade do |t|
    t.string "name", null: false
    t.boolean "production", default: false, null: false
    t.datetime "deleted_at", precision: nil
    t.datetime "created_at", precision: nil, null: false
    t.datetime "updated_at", precision: nil, null: false
    t.string "permalink", null: false
    t.index ["permalink"], name: "index_environments_on_permalink", unique: true
  end

  create_table "external_environment_variable_groups", force: :cascade do |t|
    t.string "name", null: false
    t.string "description", limit: 1024
    t.string "url", null: false
    t.bigint "project_id", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["project_id"], name: "index_external_environment_variable_groups_on_project_id"
  end

  create_table "jobs", id: :serial, force: :cascade do |t|
    t.text "command", null: false
    t.integer "user_id", null: false
    t.integer "project_id", null: false
    t.string "status", default: "pending"
    t.text "output"
    t.datetime "created_at", precision: nil
    t.datetime "updated_at", precision: nil
    t.string "commit"
    t.string "tag"
    t.integer "canceller_id"
    t.index ["project_id"], name: "index_jobs_on_project_id"
    t.index ["status"], name: "index_jobs_on_status"
    t.index ["user_id"], name: "index_jobs_on_user_id"
  end

  create_table "locks", id: :serial, force: :cascade do |t|
    t.integer "resource_id"
    t.integer "user_id", null: false
    t.datetime "created_at", precision: nil
    t.datetime "updated_at", precision: nil
    t.datetime "deleted_at", precision: nil
    t.string "description", limit: 1024
    t.boolean "warning", default: false, null: false
    t.datetime "delete_at", precision: nil
    t.string "resource_type"
    t.index ["resource_id", "resource_type", "deleted_at"], name: "index_locks_on_resource_id_and_resource_type_and_deleted_at", unique: true
  end

  create_table "oauth_access_grants", id: :serial, force: :cascade do |t|
    t.integer "resource_owner_id", null: false
    t.integer "application_id", null: false
    t.string "token", null: false
    t.integer "expires_in", null: false
    t.text "redirect_uri", null: false
    t.datetime "created_at", precision: nil, null: false
    t.datetime "revoked_at", precision: nil
    t.string "scopes"
    t.index ["application_id"], name: "index_oauth_access_grants_on_application_id"
    t.index ["token"], name: "index_oauth_access_grants_on_token", unique: true
  end

  create_table "oauth_access_tokens", id: :serial, force: :cascade do |t|
    t.integer "resource_owner_id"
    t.integer "application_id"
    t.string "token", null: false
    t.string "refresh_token"
    t.integer "expires_in"
    t.datetime "revoked_at", precision: nil
    t.datetime "created_at", precision: nil, null: false
    t.string "scopes"
    t.string "previous_refresh_token", default: "", null: false
    t.string "description"
    t.datetime "last_used_at", precision: nil
    t.index ["application_id"], name: "index_oauth_access_tokens_on_application_id"
    t.index ["refresh_token"], name: "index_oauth_access_tokens_on_refresh_token", unique: true
    t.index ["resource_owner_id"], name: "index_oauth_access_tokens_on_resource_owner_id"
    t.index ["token"], name: "index_oauth_access_tokens_on_token", unique: true
  end

  create_table "oauth_applications", id: :serial, force: :cascade do |t|
    t.string "name", null: false
    t.string "uid", null: false
    t.string "secret", null: false
    t.text "redirect_uri", null: false
    t.string "scopes", default: "", null: false
    t.datetime "created_at", precision: nil, null: false
    t.datetime "updated_at", precision: nil, null: false
    t.boolean "confidential", default: true, null: false
    t.index ["uid"], name: "index_oauth_applications_on_uid", unique: true
  end

  create_table "outbound_webhook_stages", force: :cascade do |t|
    t.integer "stage_id", null: false
    t.integer "outbound_webhook_id", null: false
    t.datetime "created_at", precision: nil, null: false
    t.datetime "updated_at", precision: nil, null: false
    t.index ["outbound_webhook_id", "stage_id"], name: "index_on_outbound_webhook_id", unique: true
    t.index ["stage_id"], name: "index_outbound_webhook_stages_on_stage_id"
  end

  create_table "outbound_webhooks", id: :serial, force: :cascade do |t|
    t.datetime "created_at", precision: nil, null: false
    t.datetime "updated_at", precision: nil, null: false
    t.string "url", null: false
    t.string "username"
    t.string "password"
    t.boolean "global", default: false, null: false
    t.string "auth_type", null: false
    t.boolean "insecure", default: false, null: false
    t.boolean "before_deploy", default: false, null: false
    t.string "status_path"
    t.boolean "disabled", default: false, null: false
    t.string "name"
    t.index ["name"], name: "index_outbound_webhooks_on_name", unique: true
  end

  create_table "project_environment_variable_groups", id: :serial, force: :cascade do |t|
    t.integer "project_id", null: false
    t.integer "environment_variable_group_id", null: false
    t.index ["environment_variable_group_id"], name: "project_environment_variable_groups_group_id"
    t.index ["project_id", "environment_variable_group_id"], name: "project_environment_variable_groups_unique_group_id", unique: true
  end

  create_table "projects", id: :serial, force: :cascade do |t|
    t.string "name", null: false
    t.string "repository_url", null: false
    t.datetime "deleted_at", precision: nil
    t.datetime "created_at", precision: nil
    t.datetime "updated_at", precision: nil
    t.string "token"
    t.string "release_branch"
    t.string "permalink", null: false
    t.text "description"
    t.string "owner"
    t.boolean "include_new_deploy_groups", default: false, null: false
    t.string "docker_release_branch"
    t.string "release_source", default: "any", null: false
    t.integer "build_command_id"
    t.text "dashboard"
    t.boolean "docker_image_building_disabled", default: false, null: false
    t.string "dockerfiles"
    t.string "ignore_pending_checks"
    t.index ["build_command_id"], name: "index_projects_on_build_command_id"
    t.index ["permalink"], name: "index_projects_on_permalink", unique: true
    t.index ["token"], name: "index_projects_on_token", unique: true
  end

  create_table "releases", id: :serial, force: :cascade do |t|
    t.integer "project_id", null: false
    t.string "commit", null: false
    t.string "number", limit: 20, default: "1", null: false
    t.integer "author_id", null: false
    t.datetime "created_at", precision: nil
    t.datetime "updated_at", precision: nil
    t.index ["project_id", "number"], name: "index_releases_on_project_id_and_number", unique: true
  end

  create_table "secret_sharing_grants", force: :cascade do |t|
    t.string "key", null: false
    t.integer "project_id", null: false
    t.datetime "created_at", precision: nil, null: false
    t.datetime "updated_at", precision: nil, null: false
    t.index ["key"], name: "index_secret_sharing_grants_on_key"
    t.index ["project_id", "key"], name: "index_secret_sharing_grants_on_project_id_and_key", unique: true
  end

  create_table "secrets", id: :string, force: :cascade do |t|
    t.string "encrypted_value", null: false
    t.string "encrypted_value_iv", null: false
    t.string "encryption_key_sha", null: false
    t.integer "updater_id", null: false
    t.integer "creator_id", null: false
    t.datetime "created_at", precision: nil, null: false
    t.datetime "updated_at", precision: nil, null: false
    t.boolean "visible", default: false, null: false
    t.string "comment"
    t.datetime "deprecated_at", precision: nil
    t.index ["id"], name: "index_secrets_on_id", unique: true
  end

  create_table "slack_webhooks", id: :serial, force: :cascade do |t|
    t.text "webhook_url", null: false
    t.string "channel"
    t.integer "stage_id", null: false
    t.datetime "created_at", precision: nil
    t.datetime "updated_at", precision: nil
    t.boolean "before_deploy", default: false, null: false
    t.boolean "buddy_box", default: false, null: false
    t.boolean "on_deploy_failure", default: false, null: false
    t.boolean "buddy_request", default: false, null: false
    t.boolean "on_deploy_success", default: false, null: false
    t.index ["stage_id"], name: "index_slack_webhooks_on_stage_id"
  end

  create_table "stage_commands", id: :serial, force: :cascade do |t|
    t.integer "stage_id"
    t.integer "command_id"
    t.integer "position", default: 0, null: false
    t.datetime "created_at", precision: nil
    t.datetime "updated_at", precision: nil
    t.datetime "deleted_at", precision: nil
    t.index ["command_id"], name: "index_stage_commands_on_command_id"
    t.index ["stage_id"], name: "index_stage_commands_on_stage_id"
  end

  create_table "stages", id: :serial, force: :cascade do |t|
    t.string "name", null: false
    t.integer "project_id", null: false
    t.datetime "created_at", precision: nil
    t.datetime "updated_at", precision: nil
    t.string "notify_email_address"
    t.integer "order", null: false
    t.datetime "deleted_at", precision: nil
    t.boolean "confirm", default: true, null: false
    t.boolean "update_github_pull_requests", default: false, null: false
    t.boolean "deploy_on_release", default: false, null: false
    t.boolean "production", default: false, null: false
    t.boolean "use_github_deployment_api", default: false, null: false
    t.string "permalink", null: false
    t.text "dashboard"
    t.boolean "email_committers_on_automated_deploy_failure", default: false, null: false
    t.string "static_emails_on_automated_deploy_failure"
    t.boolean "no_code_deployed", default: false, null: false
    t.boolean "is_template", default: false, null: false
    t.integer "template_stage_id"
    t.boolean "jenkins_email_committers", default: false, null: false
    t.boolean "run_in_parallel", default: false, null: false
    t.boolean "jenkins_build_params", default: false, null: false
    t.boolean "cancel_queued_deploys", default: false, null: false
    t.boolean "no_reference_selection", default: false, null: false
    t.boolean "periodical_deploy", default: false, null: false
    t.boolean "builds_in_environment", default: false, null: false
    t.float "average_deploy_time"
    t.string "default_reference"
    t.boolean "full_checkout", default: false, null: false
    t.boolean "allow_redeploy_previous_when_failed", default: false, null: false
    t.string "github_pull_request_comment"
    t.index ["project_id", "permalink"], name: "index_stages_on_project_id_and_permalink", unique: true
    t.index ["template_stage_id"], name: "index_stages_on_template_stage_id"
  end

  create_table "stars", id: :serial, force: :cascade do |t|
    t.integer "user_id", null: false
    t.integer "project_id", null: false
    t.datetime "created_at", precision: nil
    t.datetime "updated_at", precision: nil
    t.index ["user_id", "project_id"], name: "index_stars_on_user_id_and_project_id", unique: true
  end

  create_table "user_project_roles", id: :serial, force: :cascade do |t|
    t.integer "project_id", null: false
    t.integer "user_id", null: false
    t.integer "role_id", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["project_id"], name: "index_user_project_roles_on_project_id"
    t.index ["user_id", "project_id"], name: "index_user_project_roles_on_user_id_and_project_id", unique: true
  end

  create_table "users", id: :serial, force: :cascade do |t|
    t.string "name", null: false
    t.string "email"
    t.datetime "created_at", precision: nil
    t.datetime "updated_at", precision: nil
    t.integer "role_id", default: 0, null: false
    t.datetime "deleted_at", precision: nil
    t.string "external_id"
    t.boolean "desktop_notify", default: false, null: false
    t.boolean "integration", default: false, null: false
    t.boolean "access_request_pending", default: false, null: false
    t.string "time_format", default: "relative", null: false
    t.datetime "last_login_at", precision: nil
    t.datetime "last_seen_at", precision: nil
    t.string "github_username"
    t.index ["external_id", "deleted_at"], name: "index_users_on_external_id_and_deleted_at", unique: true
  end

  create_table "vault_servers", id: :serial, force: :cascade do |t|
    t.string "name", null: false
    t.string "address", null: false
    t.string "encrypted_token", null: false
    t.string "encrypted_token_iv", null: false
    t.string "encryption_key_sha", null: false
    t.boolean "tls_verify", default: false, null: false
    t.text "ca_cert"
    t.datetime "created_at", precision: nil, null: false
    t.datetime "updated_at", precision: nil, null: false
    t.boolean "versioned_kv", default: false, null: false
    t.boolean "preferred_reader", default: false, null: false
    t.index ["name"], name: "index_vault_servers_on_name", unique: true
  end

  create_table "versions", id: :serial, force: :cascade do |t|
    t.string "item_type", null: false
    t.integer "item_id", null: false
    t.string "event", null: false
    t.string "whodunnit"
    t.text "object"
    t.datetime "created_at", precision: nil
    t.index ["item_type", "item_id"], name: "index_versions_on_item_type_and_item_id"
  end

  create_table "webhooks", id: :serial, force: :cascade do |t|
    t.integer "project_id", null: false
    t.integer "stage_id", null: false
    t.string "branch", null: false
    t.datetime "created_at", precision: nil
    t.datetime "updated_at", precision: nil
    t.datetime "deleted_at", precision: nil
    t.string "source", null: false
    t.boolean "disabled", default: false, null: false
    t.index ["project_id", "branch"], name: "index_webhooks_on_project_id_and_branch"
    t.index ["stage_id", "branch"], name: "index_webhooks_on_stage_id_and_branch"
  end

  add_foreign_key "oauth_access_grants", "oauth_applications", column: "application_id"
  add_foreign_key "oauth_access_tokens", "oauth_applications", column: "application_id"
end
