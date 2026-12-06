require "cucumber/rails"
require "capybara/rails"
require "capybara/cucumber"

ActionController::Base.allow_rescue = false

DatabaseCleaner.strategy = :transaction
Cucumber::Rails::Database.javascript_strategy = :truncation

Capybara.default_driver = :rack_test
Capybara.default_host = "http://www.example.com"
