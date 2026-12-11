if ENV["COVERAGE"]
  require "simplecov"
  SimpleCov.start do
    skip "/spec/"
    skip "/config/"
  end

  SimpleCov.minimum_coverage 90
end
