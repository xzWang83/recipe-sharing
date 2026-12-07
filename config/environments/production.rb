Rails.application.configure do
  config.enable_reloading = false
  config.eager_load = true
  config.consider_all_requests_local = false
  config.public_file_server.enabled = true
  config.force_ssl = ENV["HTTPS_ONLY"] == "1"
  config.assume_ssl = config.force_ssl
  config.secret_key_base = ENV.fetch("SECRET_KEY_BASE") unless ENV["SECRET_KEY_BASE_DUMMY"]
  config.hosts << ENV["APP_HOST"] if ENV["APP_HOST"].present?
  config.logger = ActiveSupport::TaggedLogging.logger($stdout)
  config.active_record.dump_schema_after_migration = false
end
