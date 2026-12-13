# frozen_string_literal: true
source 'https://rubygems.org'

# gems that have rails engines are are always needed
group :preload do
  rails_version = '~> 8.1.0'
  gem 'railties', rails_version
  gem 'actioncable', rails_version
  gem 'actionmailer', rails_version
  gem 'activerecord', rails_version

  gem 'csv'
  gem 'dotenv'
  gem 'marco-polo' # TODO: https://github.com/arches/marco-polo/pull/16

  # AR extensions
  gem 'goldiloader'
  gem 'pagy'
  gem 'audited'
  gem 'soft_deletion'
  gem 'doorkeeper'
  gem 'mail'
end

gem 'dogstatsd-ruby'
gem 'puma'
gem 'attr_encrypted'
gem 'sawyer'
gem 'oauth2'
gem 'omniauth'
gem 'omniauth-github'
gem 'omniauth-rails_csrf_protection'
gem 'octokit'
gem 'faraday'
gem 'faraday-http-cache'
gem 'faraday-retry'
gem 'warden'
gem 'active_hash'
gem 'ansible'
gem 'commonmarker'
gem 'coderay'
gem 'concurrent-ruby'
gem 'lograge'
gem 'logstash-event'
gem 'diffy'
gem 'large_object_store'
gem 'parallel'
gem 'ostruct'

# treat included plugins like gems
# listed one by one because Dependabot cannot parse a dynamic gemspec path
gemspec path: 'plugins/env'
gemspec path: 'plugins/github'
gemspec path: 'plugins/rollbar'
gemspec path: 'plugins/slack_webhooks'

gem 'pg'

group :assets do
  gem 'sprockets-rails'
  gem 'sprockets'
  gem 'sass-rails'
  gem 'uglifier'
  gem 'bootstrap-sass'
  gem 'momentjs-rails'
  gem 'bootstrap3-datetimepicker-rails'
end

group :debugging do
  gem 'pry-byebug'
  gem 'pry-rails'
  gem 'pry-rescue'
  gem 'pry-stack_explorer'
end

group :development, :test do
  gem 'bootsnap'
  gem 'brakeman'
  gem 'rubocop'
  gem 'rubocop-rails'
  gem 'flay'
  gem 'parallel_tests'
  gem 'forking_test_runner'
end

group :test do
  gem 'rails-controller-testing'
  gem 'maxitest'
  gem 'mocha'
  gem 'webmock'
  gem 'single_cov'
  gem 'bundler-audit', require: false
end
