# frozen_string_literal: true
require_relative '../test_helper'

SingleCov.not_covered!

describe "database schema" do
  # The application's tables, keyed by name, with the columns the test database reports for each.
  let_all(:table_columns) do
    connection = ActiveRecord::Base.connection
    internal = [ActiveRecord::Base.schema_migrations_table_name, ActiveRecord::Base.internal_metadata_table_name]
    tables = (connection.tables - internal).index_with { |table| connection.columns(table) }

    tables.size.must_be :>, 10
    tables.freeze
  end

  it "does not have limits too big for postgres in schema" do
    bad = table_columns.flat_map do |table, columns|
      columns.select { |c| c.limit && c.limit > 1073741823 }.map do |column|
        "#{table} #{column.name} has too large of a limit... use 1073741823 or lower"
      end
    end

    assert bad.empty?, bad.join("\n")
  end

  it "has created/updated for all tables" do
    bad = table_columns.reject { |_, columns| (["created_at", "updated_at"] - columns.map(&:name)).empty? }.keys

    # ignored tables
    bad -= [
      "audits",
      "deploy_groups_stages",
      "environment_variables",
      "environment_variable_groups",
      "oauth_access_grants",
      "oauth_access_tokens",
      "project_environment_variable_groups",
      "versions"
    ]

    bad.map! { |table, _| "#{table} needs updated_at/created_at or be ignored here" }.join("\n")
    assert bad.empty?, bad
  end

  it "does not have 3-state booleans (nil/false/true)" do
    bad = table_columns.flat_map do |table, columns|
      columns.select { |c| c.type == :boolean && c.null }.map { |c| "#{table}.#{c.name}" }
    end

    assert bad.empty?, "Boolean columns missing a default or null: false\n#{bad.join("\n")}"
  end
end
