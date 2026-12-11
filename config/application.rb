require_relative "boot"

require "rails"
# Pick the frameworks we use (no ActionMailer/Mailbox/Text, ActiveStorage, or ActionCable).
require "active_model/railtie"
require "active_job/railtie"
require "active_record/railtie"
require "action_controller/railtie"
require "action_view/railtie"

Bundler.require(*Rails.groups)

module CuhkFacilityMaintenance
  class Application < Rails::Application
    config.load_defaults 8.1

    # This app has no ActionMailer/Mailbox/Text/ActiveStorage/Cable.
    config.autoload_lib(ignore: %w[assets tasks])

    config.filter_parameters += %i[password password_digest secret token]
    config.time_zone = "Hong Kong"
    config.active_record.default_timezone = :local
  end
end
