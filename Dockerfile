# syntax=docker/dockerfile:1
FROM ruby:3.3.8-slim

# puma compiles a small native extension; sqlite3 usually ships precompiled.
RUN apt-get update -qq && \
    apt-get install -y --no-install-recommends build-essential libsqlite3-dev git && \
    rm -rf /var/lib/apt/lists/*

WORKDIR /app

COPY Gemfile Gemfile.lock ./
RUN bundle lock --add-platform x86_64-linux || true
RUN bundle install --jobs 4 --retry 3

COPY . .

ENV RAILS_ENV=production \
    RAILS_LOG_TO_STDOUT=true \
    RAILS_SERVE_STATIC_FILES=true \
    SECRET_KEY_BASE=dev_only_change_me_in_production

RUN bundle exec rails db:prepare || true

EXPOSE 3000
CMD ["bundle", "exec", "puma", "-C", "config/puma.rb"]
