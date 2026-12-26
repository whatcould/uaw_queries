Sentry.init do |config|
  config.dsn = Rails.application.credentials.sentry_dsn
  config.breadcrumbs_logger = [:active_support_logger, :http_logger]
  config.enabled_environments = %w[production]

  # Add data like the user's IP address and HTTP request bodies,
  # see https://docs.sentry.io/platforms/ruby/configuration/options/#data_collection for more info
  config.data_collection.user_info = true
  config.data_collection.http_bodies = [:incoming_request, :outgoing_request]
end