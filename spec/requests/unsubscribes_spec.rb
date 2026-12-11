require "rails_helper"

RSpec.describe "Unsubscribes", type: :request do
  let(:user) { create(:user) }
  let(:token) { user.generate_token_for(:unsubscribe) }

  describe "GET /unsubscribe/:token" do
    it "renders the confirmation page" do
      get unsubscribe_path(token)

      expect(response).to have_http_status(:ok)
      expect(user.reload).to be_reminders_enabled
    end

    it "redirects for an invalid token" do
      get unsubscribe_path("invalid-token")

      expect(response).to redirect_to(root_path)
      expect(flash[:alert]).to eq(I18n.t("unsubscribes.invalid"))
    end
  end

  describe "POST /unsubscribe/:token" do
    it "disables reminders" do
      post unsubscribe_path(token)

      expect(response).to redirect_to(root_path)
      expect(user.reload).not_to be_reminders_enabled
    end

    it "redirects without changing preferences for an invalid token" do
      post unsubscribe_path("invalid-token")

      expect(response).to redirect_to(root_path)
      expect(flash[:alert]).to eq(I18n.t("unsubscribes.invalid"))
      expect(user.reload).to be_reminders_enabled
    end
  end
end
