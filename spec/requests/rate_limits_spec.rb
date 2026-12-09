require "rails_helper"

RSpec.describe "Rate limits on authentication", type: :request do
  let(:user) { create(:user) }

  it "stops password guessing after 10 attempts in 3 minutes" do
    10.times do
      post user_session_path, params: { user: { email: user.email, password: "wrong password!" } }
    end

    post user_session_path, params: { user: { email: user.email, password: "correct horse battery" } }

    expect(response).to redirect_to(new_user_session_path)
    expect(flash[:alert]).to eq("Too many attempts. Please wait a few minutes and try again.")
  end

  it "allows sign-in again once the window has passed" do
    10.times { post user_session_path, params: { user: { email: user.email, password: "nope nope nope" } } }

    travel 4.minutes do
      post user_session_path, params: { user: { email: user.email, password: "correct horse battery" } }
      expect(response).to redirect_to(root_path)
    end
  end

  it "limits password reset requests" do
    5.times { post user_password_path, params: { user: { email: user.email } } }
    post user_password_path, params: { user: { email: user.email } }

    expect(response).to redirect_to(new_user_password_path)
    expect(ActionMailer::Base.deliveries.size).to eq(5)
  end
end
