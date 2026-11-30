FROM ruby:4.0.10-alpine AS base
ENV BUNDLE_WITHOUT=development:test

FROM base AS build

RUN apk add --no-cache build-base

WORKDIR /app
COPY Gemfile Gemfile.lock ./
RUN bundle install --jobs 4

FROM base

RUN apk add --no-cache ffmpeg \
 && adduser -D -u 1000 app \
 && mkdir /cache \
 && chown app:app /cache

WORKDIR /app
COPY --from=build /usr/local/bundle /usr/local/bundle
COPY . .

USER app
ENV RACK_ENV=production VIDEOS_DIR=/videos CACHE_DIR=/cache PORT=8765 \
    SCAN_INTERVAL=60
EXPOSE 8765
VOLUME /cache

CMD ["bundle", "exec", "puma", "-C", "config/puma.rb"]
