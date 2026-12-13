# frozen_string_literal: true
require_relative '../test_helper'

SingleCov.covered! uncovered: 3

describe Deploy do
  let(:project) { projects(:test) }
  let(:user) { users(:deployer) }
  let(:user2) { users(:admin) }
  let(:stage) { stages(:test_staging) }
  let(:deploy) { deploys(:succeeded_test) }

  describe "#summary" do
    let!(:deploy) { create_deploy! }

    it "shows the deployer" do
      deploy.summary.must_equal "Deployer deployed baz to Staging"
    end

    it "shows soft delete user" do
      deploy.user.soft_delete!(validate: false)
      deploy.reload
      deploy.summary.must_equal "Deployer deployed baz to Staging"
    end

    it "shows hard delete user" do
      deploy.user.delete
      deploy.reload
      deploy.summary.must_equal "Deleted User deployed baz to Staging"
    end

    it "shows soft delete stage when INCLUDE_DELETED" do
      deploy.stage.soft_delete!(validate: false)
      deploy.reload
      Stage.with_deleted { deploy.summary.must_equal "Deployer deployed baz to Staging" }
    end

    it "can show project" do
      deploy.summary(show_project: true).must_equal "Deployer deployed baz to Foo Staging"
    end

    {
      "pending"    => "Deployer is about to deploy baz to Staging",
      "running"    => "Deployer is deploying baz to Staging",
      "succeeded"  => "Deployer deployed baz to Staging",
      "cancelled"  => "Samson cancelled Deployer's deploy of baz to Staging", # might not be done by the user
      "cancelling" => "Samson is cancelling Deployer's deploy of baz to Staging", # might not be done by the user
      "failed"     => "Deployer failed to deploy baz to Staging",
      "errored"    => "Deployer encountered an error deploying baz to Staging"
    }.each do |status, message|
      it "#{status} reads naturally" do
        deploy.job.status = status
        deploy.summary.must_equal message
      end
    end

    it "shows canceller when it was regularly cancelled" do
      deploy.job.status = "cancelled"
      deploy.job.canceller = users(:admin)
      deploy.summary.must_equal "Admin cancelled Deployer's deploy of baz to Staging"
    end
  end

  describe "#summary_for_timeline" do
    {
      "pending"    => "staging is about to deploy to Staging",
      "running"    => "staging is deploying to Staging",
      "succeeded"  => "staging was deployed to Staging",
      "cancelled"  => "staging deploy to Staging is cancelled", # might not be done by the user
      "cancelling" => "staging deploy to Staging is cancelling", # might not be done by the user
      "failed"     => "staging failed to deploy to Staging",
      "errored"    => "staging deploy to Staging is errored"
    }.each do |status, message|
      it "#{status} reads naturally" do
        deploy.job.status = status
        deploy.summary_for_timeline.must_equal message
      end
    end
  end

  describe "#job_execution_queue_name" do
    it "queues base on it's stage when it cannot execute in parallel" do
      deploy.job_execution_queue_name.must_equal "stage-#{stage.id}"
    end

    it "does not queue when it can execute in parallel" do
      deploy.stage.run_in_parallel = true
      deploy.job_execution_queue_name.must_be_nil
    end
  end

  describe "#commit" do
    before { deploy.job.commit = 'abcdef' }

    it "returns the jobs commit" do
      deploy.commit.must_equal "abcdef"
    end

    it "falls back to deploys reference" do
      deploy.job.commit = nil
      deploy.commit.must_equal "staging"
    end
  end

  describe "#previous_deploy" do
    it "finds previous failed deploy" do
      create_deploy!
      deploy2 = create_deploy!(job: create_job!(status: "errored"))
      deploy3 = create_deploy!

      deploy3.previous_deploy.must_equal deploy2
    end
  end

  describe "#previous_succeeded_deploy" do
    it "returns the deploy prior to that deploy" do
      deploy1 = create_deploy!
      deploy2 = create_deploy!
      deploy3 = create_deploy!

      deploy2.previous_succeeded_deploy.must_equal deploy1
      deploy3.previous_succeeded_deploy.must_equal deploy2
    end

    it "excludes non-succeeded deploys" do
      deploy1 = create_deploy!
      create_deploy!(job: create_job!(status: "errored"))
      deploy3 = create_deploy!

      deploy3.previous_succeeded_deploy.must_equal deploy1
    end
  end

  describe "#next_succeeded_deploy" do
    it 'returns the next succeeded deploy' do
      deploy1 = create_deploy!
      create_deploy!(job: create_job!(status: "errored"))
      deploy3 = create_deploy!

      deploy1.next_succeeded_deploy.must_equal deploy3
    end
  end

  describe "#previous_commit" do
    it "return the commit of previous succeeded deploy" do
      deploy1 = create_deploy!(job: create_job!(commit: "1"))
      create_deploy!(job: create_job!(commit: "2", status: "errored"))
      deploy3 = create_deploy!(job: create_job!(commit: "3"))

      deploy3.previous_commit.must_equal deploy1.commit
    end
  end

  describe "#changeset" do
    it "creates a changeset to the previous deploy" do
      deploy.changeset.instance_variable_get(:@reference).must_equal "abcabcaaabcabcaaabcabcaaabcabcaaabcabca1"
    end
  end

  describe "#production" do
    it "checks if stage is production" do
      deploy.production.must_equal false
    end
  end

  describe ".start_deploys_waiting_for_restart!" do
    before { deploy.job.update_column(:status, 'pending') }

    it "starts deploys that we put on hold" do
      DeployService.any_instance.expects(:confirm_deploy)
      Deploy.start_deploys_waiting_for_restart!
      deploy.reload
      deploy.updated_at.must_be :>, 2.seconds.ago # did expire caches
      deploy.started_at.must_be :<, 1.year.ago # did not update started_at
    end

    it "starts deploys in correct order" do
      other = deploys(:succeeded_production_test)
      other.job.update_column(:status, 'pending')
      Deploy.any_instance.expects(:start).times(2).with do
        later = 1.minute.from_now
        Time.stubs(:now).returns later # make the clock tick a few seconds so we can rely on updated_at
        true
      end

      Deploy.start_deploys_waiting_for_restart!

      deploy.id.must_be :<, other.id
      deploy.reload.updated_at.must_be :<, other.reload.updated_at
    end
  end

  describe ".active" do
    it "finds all active deploys" do
      deploy.job.update_column(:status, 'running')
      Deploy.active.must_equal [deploy]
    end
  end

  describe ".active_count" do
    it "counts all active deploys" do
      deploy.job.update_column(:status, 'running')
      Deploy.active_count.must_equal 1
    end

    it "caches the result" do
      Deploy.active_count.must_equal 0
      deploy.job.update_column(:status, 'running')
      Deploy.active_count.must_equal 0
    end
  end

  describe ".pending" do
    it "finds all pending deploys" do
      deploy.job.update_column(:status, 'pending')
      Deploy.pending.must_equal [deploy]
    end
  end

  describe ".running" do
    it "finds all running deploys" do
      deploy.job.update_column(:status, 'running')
      Deploy.running.must_equal [deploy]
    end
  end

  describe ".succeeded" do
    it "finds all succeeded deploys" do
      Deploy.succeeded.must_equal [deploys(:succeeded_production_test), deploys(:succeeded_test)]
    end
  end

  describe ".finished_naturally" do
    it "finds all succeeded or failed deploys" do
      Deploy.finished_naturally.map(&:id).sort.must_equal(
        [deploys(:succeeded_production_test), deploys(:succeeded_test), deploys(:failed_staging_test)].map(&:id).sort
      )
    end
  end

  describe ".prior_to" do
    let(:deploys) { Array.new(3).map { create_deploy! } }
    let(:prod_stage) { stages(:test_production) }
    let(:prod_deploy) { create_deploy!(stage: prod_stage) }

    before do
      Deploy.delete_all
      deploys
      prod_deploy
    end

    it "scopes the records to deploys prior to the one passed in" do
      stage.deploys.prior_to(deploys[1]).first.must_equal deploys[0]
    end

    it "does not scope for new deploys" do
      stage.deploys.prior_to(Deploy.new).first.must_equal deploys[2]
    end

    it "properly scopes new deploys to the correct stage" do
      prod_stage.deploys.prior_to(Deploy.new).first.must_equal prod_deploy
    end
  end

  describe ".next" do
    let(:deploys) { Array.new(3).map { create_deploy! } }
    let(:prod_stage) { stages(:test_production) }
    let(:other_deploy) { create_deploy!(stage: prod_stage) }

    before do
      Deploy.delete_all
      deploys
      other_deploy
    end

    it 'scopes the records to deploys after the one passed in' do
      stage.deploys.after(deploys[1]).first.must_equal deploys[2]
    end

    it 'properly scopes new deploys to the correct stage' do
      stage.deploys.after(deploys[2]).must_equal []
    end
  end

  describe ".for_user" do
    let!(:deploy_one) { create_deploy!(job_attributes: {user: user}) }
    let!(:deploy_two) { create_deploy!(job_attributes: {user: user2}) }
    let!(:deploy_three) { create_deploy!(job_attributes: {user: user}) }

    it "finds  all the deploys for the given user" do
      Deploy.for_user(user).to_a.sort.must_equal([deploy_one, deploy_three])
    end
  end

  describe ".last_deploys_for_projects" do
    before do
      Project.any_instance.stubs(:valid_repository_url).returns(true)
    end

    let!(:project_b) { Project.create!(name: "hello", repository_url: "git://foo.com:hello/world.git") }

    it "returns a deploy for each Project" do
      create_deploy!(project: project_b)

      result = Deploy.last_deploys_for_projects.to_a
      result.map(&:project_id).sort.must_equal [project.id, project_b.id].sort
      result.each { |d| d.must_be_instance_of Deploy }
    end
  end

  describe "#url" do
    it 'builds an address for a deploy' do
      deploy.url.must_equal "http://www.test-url.com/projects/foo/deploys/#{deploy.id}"
    end
  end

  describe "#status_url" do
    it "builds an address for a deploy status" do
      deploy.status_url.must_equal "http://www.test-url.com/projects/foo/deploys/#{deploy.id}/status.json"
    end
  end

  describe "#short_reference" do
    it "returns the first seven characters if the reference looks like a SHA" do
      deploy = Deploy.new(reference: "8e7c20937de160905e8ffb13be72eb483ab4170a")
      deploy.short_reference.must_equal "8e7c209"
    end

    it "returns the full reference if it doesn't look like a SHA" do
      deploy = Deploy.new(reference: "foobarbaz")
      deploy.short_reference.must_equal "foobarbaz"
    end
  end

  describe "#exact_reference" do
    it "returns versioned release" do
      deploy = Deploy.new(reference: "v1", job: Job.new(commit: "abcdefgabcdefg"))
      deploy.exact_reference.must_equal "v1"
    end

    it "returns short sha if reference is not exact" do
      deploy = Deploy.new(reference: "master", job: Job.new(commit: "abcdefgabcdefg"))
      deploy.exact_reference.must_equal "abcdefg"
    end
  end

  describe "#references?" do
    before do
      deploy.reference.wont_equal deploy.job.commit
      deploy.reload # so sql count assertions are meaningful
    end

    it "references a matching reference" do
      assert deploy.references?(deploy.reference)
    end

    it "references a matching commit" do
      assert deploy.references?(deploy.job.commit)
    end

    it "does not reference a non-matching reference" do
      assert_sql_queries 0 do
        refute deploy.references?("foo")
      end
    end

    it "does not reference a non-matching commit" do
      assert_sql_queries 1 do
        refute deploy.references?("a" * 40)
      end
    end
  end

  describe "#validate_stage_is_unlocked" do
    def deploy
      create_deploy!(job_attributes: {user: user})
    end

    it("can deploy") { deploy }

    it "can deploy when locked by myself" do
      stage.create_lock!(user: user)
      deploy
    end

    it "cannot deploy when locked by someone else" do
      stage.create_lock!(user: user2)
      assert_raise(ActiveRecord::RecordInvalid) { deploy }
    end

    it "can update a deploy while something else is deployed" do
      create_deploy!(job_attributes: {user: user, status: "running"})
      deploys(:succeeded_test).update!(release: false)
    end
  end

  describe "#validate_stage_uses_deploy_groups_properly" do
    def deploy
      create_deploy!(job_attributes: {user: user})
    end

    before do
      stage.commands.first.update_column(:command, "echo $DEPLOY_GROUPS")
      DeployGroup.stubs(enabled?: true)
    end

    it "is valid when using $DEPLOY_GROUPS and having deploy groups selected" do
      deploy
    end

    describe "when not selecting deploy groups" do
      before { stage.deploy_groups.clear }

      it "is invalid" do
        e = assert_raise(ActiveRecord::RecordInvalid) { deploy }
        e.message.must_equal \
          "Validation failed: Stage contains at least one command using the $DEPLOY_GROUPS " \
          "environment variable, but there are no Deploy Groups associated with this stage."
      end

      it "valid when not using $DEPLOY_GROUPS" do
        DeployGroup.unstub(:enabled?)
        deploy
      end
    end
  end

  describe ".csv_header" do
    it "has as many elements as csv_line does" do
      Deploy.csv_header.size.must_equal deploy.csv_line.size
    end

    it "labels the columns" do
      Deploy.csv_header.must_equal [
        "Deploy Number", "Project Name", "Deploy Summary", "Deploy Commit", "Deploy Status", "Deploy Updated",
        "Deploy Created", "Deployer Name", "Deployer Email", "Stage Name", "Production Flag", "Code deployed",
        "Project Deleted On", "Deploy Groups"
      ]
    end
  end

  describe "#csv_line" do
    let(:deployer) { users(:super_admin) }
    let(:prod) { stages(:test_production) }
    let(:prod_deploy) { deploys(:succeeded_production_test) }
    let(:job) { jobs(:succeeded_production_test) }
    let(:environment) { environments(:production) }

    describe "with deleted objects" do
      before do
        # replicate worse case scenario where any referenced associations are soft deleted
        prod_deploy.job.user.soft_delete!(validate: false)
        # next are fake soft_deletions: there are dependent destroys that would result in
        # deploy_groups_stages to be cleared which would make this test condition to likely
        # never occur in production but could exist
        prod_deploy.stage.deploy_groups.first.environment.update_column(:deleted_at, Time.now)
        prod_deploy.stage.project.update_column(:deleted_at, Time.new(2016, 1, 1))
        prod_deploy.stage.update_column(:deleted_at, Time.now)
        prod_deploy.reload
      end

      it "returns array with deleted object values with DeployGroups" do
        DeployGroup.stubs(enabled?: true)
        prod.update_column(:production, false) # make sure response is from environment

        # the with_deleted calls would be done in CsvJob
        CsvExportJob.new(nil).send(:with_deleted) do
          prod_deploy.csv_line.must_equal [
            prod_deploy.id,
            project.name,
            prod_deploy.summary,
            prod_deploy.commit,
            job.status,
            prod_deploy.updated_at,
            prod_deploy.start_time,
            deployer.name,
            deployer.email,
            prod.name,
            environment.production,
            !prod.no_code_deployed, # Inverted because report is reporting as code deployed
            project.deleted_at,
            prod.deploy_group_names.join('|')
          ]
        end
      end

      it "returns array with deleted object values without DeployGroups" do
        DeployGroup.stubs(enabled?: false)

        # the with_deleted as done in CsvExportJob
        CsvExportJob.new(nil).send(:with_deleted) do
          prod_deploy.csv_line.must_equal [
            prod_deploy.id,
            project.name,
            prod_deploy.summary,
            prod_deploy.commit,
            job.status,
            prod_deploy.updated_at,
            prod_deploy.start_time,
            deployer.name,
            deployer.email,
            prod.name,
            prod.production,
            !prod.no_code_deployed, # Inverted because report is reporting as code deployed
            project.deleted_at,
            ''
          ]
        end
      end
    end
  end

  describe "#trim_reference" do
    it "trims the Git reference" do
      deploy = create_deploy!(reference: " master ")
      deploy.reference.must_equal "master"
    end
  end

  describe "#duration" do
    it "shows duration" do
      deploy.updated_at = deploy.start_time + 25
      deploy.duration.must_equal 25
    end
  end

  describe "#as_json" do
    it "includes simple methods status" do
      deploy.as_json.fetch("status").must_equal "succeeded"
      deploy.as_json.must_include "url"
      deploy.as_json.must_include "production"
    end

    it "includes the summary" do
      deploy.as_json.fetch("summary").must_equal deploy.summary_for_timeline
    end

    it "does not include the status_url" do
      deploy.as_json.wont_include "status_url"
    end
  end

  def create_deploy!(attrs = {})
    default_attrs = {
      reference: "baz",
      job: create_job!(attrs.delete(:job_attributes) || {}),
      project: project
    }

    deploy_stage = attrs.delete(:stage) || stage

    deploy_stage.deploys.create!(default_attrs.merge(attrs))
  end

  def create_job!(attrs = {})
    default_attrs = {
      project: project,
      command: "echo hello world",
      status: "succeeded",
      user: user
    }

    Job.create!(default_attrs.merge(attrs))
  end
end
