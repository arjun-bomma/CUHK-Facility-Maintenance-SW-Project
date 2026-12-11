# SimpleCov must start BEFORE the Rails app is loaded so it can instrument
# application code. Starting it after `config/environment` (as the old version
# did) yields 0% coverage when the app is eager-loaded.
require "simplecov"
SimpleCov.start "rails" do
  track_files "app/**/*.rb"
  add_filter { |file| !file.filename.start_with?(File.expand_path("../app", __dir__) + "/") }
  add_filter "/spec/"
  add_filter "/features/"
  add_filter "/config/"
  add_filter "/db/"
  add_filter "/bin/"
  minimum_coverage 80
end

require "spec_helper"
ENV["RAILS_ENV"] ||= "test"
require_relative "../config/environment"
abort("The Rails environment is running in production mode!") if Rails.env.production?

require "rspec/rails"

begin
  ActiveRecord::Migration.maintain_test_schema!
rescue ActiveRecord::PendingMigrationError => e
  abort e.to_s.strip
end

Dir[Rails.root.join("spec/support/**/*.rb")].sort.each { |f| require f }

RSpec.configure do |config|
  config.fixture_paths = [Rails.root.join("spec/fixtures")]
  config.use_transactional_fixtures = true
  config.infer_spec_type_from_file_location!
  config.filter_rails_from_backtrace!
end
