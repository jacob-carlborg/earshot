FROM ruby:4.0.10-slim AS base
ENV BUNDLE_WITHOUT=test

FROM base AS build

RUN apt-get update \
 && apt-get install -y --no-install-recommends build-essential \
 && rm -rf /var/lib/apt/lists/*

WORKDIR /app
COPY Gemfile Gemfile.lock ./
RUN bundle install --jobs 4

FROM base

RUN apt-get update \
 && apt-get install -y --no-install-recommends ffmpeg \
 && rm -rf /var/lib/apt/lists/* \
 && useradd --create-home --uid 1000 app \
 && mkdir /cache \
 && chown app:app /cache

WORKDIR /app
COPY --from=build /usr/local/bundle /usr/local/bundle
COPY . .

USER app
ENV VIDEOS_DIR=/videos CACHE_DIR=/cache PORT=8765 SCAN_INTERVAL=60
EXPOSE 8765
VOLUME /cache

CMD ["bundle", "exec", "puma", "-C", "config/puma.rb"]
