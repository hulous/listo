require "rails_helper"

RSpec.describe "Security headers", type: :request do
  before { get root_path }

  it "sends a strict Content-Security-Policy with a script nonce" do
    csp = response.headers["Content-Security-Policy"]

    expect(csp).to include(
      "default-src 'self'",
      "object-src 'none'",
      "frame-ancestors 'none'",
      "base-uri 'self'",
      "form-action 'self'"
    )

    expect(csp).to match(/script-src 'self' 'nonce-[^']+'/)
    expect(csp).not_to include("unsafe-inline", "unsafe-eval")
  end

  it "puts the same nonce on the inline import map" do
    nonce = response.headers["Content-Security-Policy"][/'nonce-([^']+)'/, 1]

    expect(response.body).to include(%(nonce="#{nonce}"))
  end

  it "sends the Rails default protective headers" do
    expect(response.headers).to include(
      "X-Frame-Options" => "SAMEORIGIN",
      "X-Content-Type-Options" => "nosniff",
      "Referrer-Policy" => "strict-origin-when-cross-origin"
    )
  end

  it "disables unused browser features" do
    expect(response.headers["Permissions-Policy"]).to include("camera=()", "microphone=()", "geolocation=()")
  end
end
