if ENV["COVERAGE"]
  require "simplecov"

  SimpleCov.start "rails" do
    enable_coverage :branch

    add_filter "/spec/"
    add_filter "/config/"

    add_group "Policies", "app/policies"
    add_group "API", "app/controllers/api"
    add_group "Subscribers", "app/subscribers"
  end

  SimpleCov.minimum_coverage 90
end
