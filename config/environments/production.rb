require "active_support/core_ext/integer/time"

Rails.application.configure do
  config.enable_reloading = false
  config.eager_load = true

  config.consider_all_requests_local = false
  config.public_file_server.enabled = ENV["RAILS_SERVE_STATIC_FILES"].present?

  config.log_level = :info
  config.active_support.deprecation = :notify

  config.active_record.dump_schema_after_migration = false

  # Render/Railway terminate TLS and forward the proto header.
  config.assume_ssl = true
  config.force_ssl = true
end
