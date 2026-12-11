RSpec.configure do |config|
  # ActionMailer::Base.deliveries is a global array: empty it before each example.
  config.before { ActionMailer::Base.deliveries.clear }
end
