# syntax=docker/dockerfile:1
FROM ruby:3.3.8-slim

# build-essential: puma compiles a small native extension.
# libsqlite3-dev + git: sqlite3 gem / git tooling.
RUN apt-get update -qq && \
    apt-get install -y --no-install-recommends build-essential libsqlite3-dev git && \
    rm -rf /var/lib/apt/lists/*

WORKDIR /app

COPY Gemfile Gemfile.lock ./
# The lockfile is generated on Windows; add the Linux platform before install.
RUN bundle lock --add-platform x86_64-linux || true
RUN bundle install --jobs 4 --retry 3

COPY . .

ENV RAILS_ENV=production \
    RAILS_LOG_TO_STDOUT=true \
    RAILS_SERVE_STATIC_FILES=true

EXPOSE 3000

# Prepare the database (migrate + seed) at runtime so SQLite is writable,
# then serve. Render sets SECRET_KEY_BASE via render.yaml (generateValue).
CMD ["sh", "-c", "bundle exec rails db:prepare && exec bundle exec puma -C config/puma.rb"]
