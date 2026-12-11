# syntax=docker/dockerfile:1
FROM ruby:3.3.8-slim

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

CMD ["sh", "-c", "bundle exec ruby bin/rails db:prepare && exec bundle exec puma -C config/puma.rb"]
