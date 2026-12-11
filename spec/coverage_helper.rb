if ENV["COVERAGE"]
  require "simplecov"

  SimpleCov.start "rails" do
    enable_coverage :branch

    skip "/spec/"
    skip "/config/"

    group "Policies", "app/policies"
    group "API", "app/controllers/api"
    group "Subscribers", "app/subscribers"
  end

  SimpleCov.minimum_coverage 90
end
