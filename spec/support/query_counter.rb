module QueryCounter
  IGNORED = %w[SCHEMA TRANSACTION CACHE].freeze

  # Returns how many SQL queries the block runs (excluding schema lookups,
  # BEGIN/COMMIT and query-cache hits).
  def count_queries(&block)
    count = 0
    counter = lambda do |*, payload|
      count += 1 unless IGNORED.include?(payload[:name]) || payload[:cached]
    end
    ActiveSupport::Notifications.subscribed(counter, "sql.active_record", &block)
    count
  end
end

RSpec.configure do |config|
  config.include QueryCounter, type: :request
end
