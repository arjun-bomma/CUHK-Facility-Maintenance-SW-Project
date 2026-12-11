# syntax=docker/dockerfile:1
FROM ruby:3.3.8-slim

# build-essential: puma compiles a small native extension.
# libsqlite3-dev + git: sqlite3 gem / git tooling.
RUN apt-get update -qq && \
    apt-get install -y --no-install-recommends build-essential libsqlite3-dev libyaml-dev git && \
    rm -rf /var/lib/apt/lists/*

WORKDIR /app

COPY Gemfile Gemfile.lock ./
ENV BUNDLE_FROZEN=true BUNDLE_WITHOUT=test
RUN bundle install --jobs 4 --retry 3

COPY . .
RUN mkdir -p tmp/pids log storage

ENV RAILS_ENV=production \
    RAILS_LOG_TO_STDOUT=true \
    RAILS_SERVE_STATIC_FILES=true

EXPOSE 3000

# Prepare the database (migrate + seed) at runtime so SQLite is writable,
# then serve. Render sets SECRET_KEY_BASE via render.yaml (generateValue).
CMD ["sh", "-c", "bundle exec ruby bin/rails db:prepare && exec bundle exec puma -C config/puma.rb"]
