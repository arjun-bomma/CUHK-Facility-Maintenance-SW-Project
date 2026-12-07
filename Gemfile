source "https://rubygems.org"
ruby ">= 3.3.8"

# ---- Rails core components ----
# (skip actioncable/actionmailbox/actiontext/activestorage to avoid websocket-driver,
#  which ships no precompiled Windows binary)
gem "activesupport", "8.1.4.1"
gem "activemodel",  "8.1.4.1"
gem "activerecord", "8.1.4.1"
gem "actionpack",   "8.1.4.1"
gem "actionview",   "8.1.4.1"
gem "activejob",    "8.1.4.1"
gem "railties",     "8.1.4.1"

# ---- Database ----
gem "sqlite3", "~> 2.10"

# ---- Servers ----
gem "puma", "6.6.1"
gem "webrick", "~> 1.8"   # pure-ruby fallback for local dev

# Windows timezone database (pure Ruby, no native build)
gem "tzinfo-data", platforms: %i[windows jruby]

# ---- Ruby-core native gems pinned to the versions shipped with Ruby 3.3.8 ----
# (Rails declares these loosely, so Bundler otherwise grabs versions built for
#  newer Rubies whose .so files cannot load on 3.3.8)
gem "bigdecimal", "3.1.5"
gem "json",       "2.7.2"
gem "io-console", "0.8.2"
gem "date",       "3.3.4"
gem "stringio",   "3.1.1"
gem "strscan",    "3.0.9"
gem "psych",      "5.1.2"
gem "racc",       "1.8.1"
gem "irb",        "1.13.1"
gem "reline",     "0.5.10"
gem "rdoc",       "6.6.3.1"
gem "minitest",   "5.27.0"   # stay on 5.x; 6.x pulls prism 2.x

# ---- Testing ----
group :test do
  gem "rspec-rails", "~> 7.0"
  gem "cucumber-rails", "~> 3.0", require: false
  gem "capybara", "~> 3.40"
  gem "database_cleaner-active_record", "~> 2.2"
  gem "rails-controller-testing", "~> 1.0"
  gem "simplecov", "0.22.0", require: false
end
