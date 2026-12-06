RSpec.configure do |config|
  config.around(:each, :realtime) do |example|
    previous = ActiveJob::Base.queue_adapter
    ActiveJob::Base.queue_adapter = :inline

    example.run
  ensure
    ActiveJob::Base.queue_adapter = previous
  end
end
