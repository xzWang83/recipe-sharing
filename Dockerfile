FROM ruby:3.4.13-slim AS build
WORKDIR /app
RUN apt-get update && apt-get install -y --no-install-recommends build-essential libyaml-dev pkg-config && rm -rf /var/lib/apt/lists/*
ENV RAILS_ENV=production BUNDLE_FROZEN=true
COPY Gemfile Gemfile.lock ./
RUN bundle install
COPY . .
RUN SECRET_KEY_BASE_DUMMY=1 bundle exec ruby bin/rails assets:precompile

FROM ruby:3.4.13-slim
WORKDIR /app
ENV RAILS_ENV=production BUNDLE_FROZEN=true
COPY --from=build /usr/local/bundle /usr/local/bundle
COPY --from=build /app /app
RUN useradd --create-home --uid 10001 rails && mkdir -p storage tmp log && chown -R rails:rails storage tmp log
USER rails
EXPOSE 3000
CMD ["sh", "-c", "bundle exec ruby bin/rails db:create db:migrate && exec bundle exec ruby bin/rails server -b 0.0.0.0 -p 3000"]
