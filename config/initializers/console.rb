# frozen_string_literal: true
Rails.application.console do
  # IRB and Pry both evaluate input against the top-level object
  TOPLEVEL_BINDING.receiver.extend Samson::ConsoleExtensions

  puts "Samson version: #{SAMSON_VERSION.first(7)}" if SAMSON_VERSION

  ActiveRecord::Base.logger = Rails.logger = ActiveSupport::TaggedLogging.new(ActiveSupport::Logger.new($stdout))
  Rails.logger.level = :info if ENV['PROFILE']

  Audited.store[:audited_user] = "rails console #{ENV.fetch("USER")}"
end
