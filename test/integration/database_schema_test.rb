# frozen_string_literal: true
require_relative '../test_helper'

SingleCov.not_covered!

describe "database schema" do
  let_all(:table_definitions) do
    tables = []

    conn = mock('adapter')
    conn.stub_everything
    conn.define_singleton_method(:create_table) do |name, *_, &blk|
      table = ActiveRecord::Base.connection.send(:create_table_definition, name)
      blk.call(table)
      tables << table
    end

    ActiveRecord::Schema[8.1].stub(:define, ->(*_, &blk) { conn.instance_eval(&blk) }) do
      load 'db/schema.rb'
    end

    tables.size.must_be :>, 10
    tables.freeze
  end

  it "does not have limits too big for postgres in schema" do
    table_definitions.flat_map do |table|
      table.columns.map do |column|
        if column.options[:limit] && column.options[:limit] > 1073741823
          "#{table.name} #{column.name} has too large of a limit... use 1073741823 or lower"
        end
      end.compact
    end
  end

  it "has created/updated for all tables" do
    bad = table_definitions.reject { |t| t[:created_at] && t[:updated_at] }.map(&:name)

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
    bad = table_definitions.
      flat_map(&:columns).
      select { |c| c.type == :boolean && c.options[:null] != false }.
      map(&:name)

    assert bad.empty?, "Boolean columns missing a default or null: false\n#{bad.join("\n")}"
  end
end
