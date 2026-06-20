source "https://rubygems.org"

ruby "3.2.11"

gem "rails", "~> 7.1.5"

# MongoDB ODM
gem "mongoid", "~> 9.0"

# Background jobs
gem "sidekiq", "~> 7.3"
gem "sidekiq-throttled", "~> 1.4"

# Redis
gem "redis", "~> 5.0"

# HTTP client for Claude API
gem "faraday", "~> 2.14"

# Environment variables
gem "dotenv-rails", "~> 3.1"

group :development, :test do
  gem "rspec-rails", "~> 7.0"
  gem "factory_bot_rails"
  gem "faker"
end

group :test do
  gem "shoulda-matchers"
end

group :development do
  gem "rubocop-rails-omakase", require: false
end
gem "bootsnap", "~> 1.23"
gem "tzinfo-data"