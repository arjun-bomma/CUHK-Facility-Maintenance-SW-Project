require "active_support/core_ext/integer/time"

Rails.application.configure do
  config.enable_reloading = false
  # Keep lazy loading in test so SimpleCov measures the code the tests exercise
  # (CI and local runs then report the same, meaningful coverage number).
  config.eager_load = false

  config.public_file_server.enabled = true
  config.consider_all_requests_local = true

  # Request specs exercise real authorization; CSRF is not the subject under test.
  config.action_controller.allow_forgery_protection = false
  config.action_controller.perform_caching = false
  config.cache_store = :null_store

  config.active_support.deprecation = :stderr
end
