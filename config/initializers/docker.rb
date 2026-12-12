# frozen_string_literal: true

require 'samson/error_notifier'

if !Rails.env.test? && !ENV['PRECOMPILE'] && ENV['DOCKER_FEATURE']
  # app classes cannot be autoloaded while initializers run
  Rails.application.config.after_initialize { DockerRegistry.check_config! }

  # ensure that --cache-from is supported (v13+)
  min_version = 13
  begin
    local = Timeout.timeout(1) do
      Integer(`docker -v`[/Docker version (\d+)/, 1])
    end
    server = Timeout.timeout(1) do
      Integer(`docker info`[/Server Version: (\d+)/, 1])
    end
    if local < min_version || server < min_version
      # rubocop:disable Rails/Exit -- stops boot; the rescue below would swallow an exception
      abort "Expected docker version to be >= #{min_version}, found client: #{local} server: #{server}"
      # rubocop:enable Rails/Exit
    end
  rescue
    Rails.logger.warn "Unable to verify local docker!"
    # errors and hooks they trigger cause background threads, that would break boot_check.rb thread checker
    Samson::ErrorNotifier.notify($!) unless Rails.env.development?
  end
end
