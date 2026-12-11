if File.file?("/usr/bin/chromedriver")
  Selenium::WebDriver::Chrome::Service.driver_path = "/usr/bin/chromedriver"
end

RSpec.configure do |config|
  config.before(:each, type: :system) do
    driven_by :selenium, using: :headless_chrome, screen_size: [ 1400, 1000 ] do |options|
      options.binary = "/usr/bin/chromium"
      options.add_argument("--no-sandbox")
      options.add_argument("--disable-dev-shm-usage")
      options.add_option("goog:loggingPrefs", { browser: "ALL" })
    end
  end
end
