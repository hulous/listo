require "rails_helper"
require "json"
require_relative "../../../lib/logging/json_log_formatter"

RSpec.describe Logging::JsonLogFormatter do
  subject(:formatter) { described_class.new }

  let(:time) { Time.iso8601("2026-12-10T20:00:00.123456Z") }

  it "formats a string message as newline-terminated JSON" do
    result = JSON.parse(formatter.call("INFO", time, nil, "  Started request  \n"))

    expect(result).to eq(
      "time" => "2026-12-10T20:00:00.123Z",
      "level" => "INFO",
      "message" => "Started request"
    )
    expect(formatter.call("INFO", time, nil, "message")).to end_with("\n")
  end

  it "merges hash messages into the JSON object" do
    result = JSON.parse(formatter.call("WARN", time, nil, { event: "slow_request", duration_ms: 125 }))

    expect(result).to eq(
      "time" => "2026-12-10T20:00:00.123Z",
      "level" => "WARN",
      "event" => "slow_request",
      "duration_ms" => 125
    )
  end

  it "adds the first active tag as the request id" do
    result = formatter.tagged("request-123", "secondary") do
      JSON.parse(formatter.call("INFO", time, nil, "Completed"))
    end

    expect(result["request_id"]).to eq("request-123")
  end
end
