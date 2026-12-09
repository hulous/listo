require "rails_helper"

# The test environment turns CSRF protection off so specs need not fetch tokens.
# Here it is switched back on to prove a forged cross-site POST is refused.
RSpec.describe "CSRF protection", type: :request do
  around do |example|
    ActionController::Base.allow_forgery_protection = true

    example.run
  ensure
    ActionController::Base.allow_forgery_protection = false
  end

  it "rejects a state-changing request without a valid token" do
    sign_in(create(:user))

    expect {
      post(lists_path, params: { list: { name: "Forged" } })
    }.not_to change(List, :count)

    expect(response).to have_http_status(:unprocessable_content)
  end
end
