# frozen_string_literal: true
require_relative '../test_helper'

SingleCov.not_covered!
describe "db" do
  let(:maxitest_timeout) { 10 }

  it "can load seeds" do
    User.delete_all
    DeployGroup.delete_all
    Environment.delete_all
    Project.delete_all
    Stage.delete_all
    Release.delete_all
    Project.any_instance.expects(:clone_repository)
    assert_difference 'Project.count', +1 do
      load "db/seeds.rb" # ideally call tasks["db:seed"].execute, but that is in a different transaction
    end
  end

  it "produces the current schema from checked in migrations" do
    Rails.application.load_tasks unless defined?(Rake::Task) && Rake::Task.task_defined?("db:schema:dump")
    Rake::Task["db:schema:dump"].execute
    diff = `git diff -- db/schema.rb`
    assert diff.empty?, diff
  end
end
