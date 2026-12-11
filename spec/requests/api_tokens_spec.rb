require "rails_helper"

RSpec.describe "ApiTokens", type: :request do
  include Devise::Test::IntegrationHelpers

  let(:user) { create(:user) }

  before { sign_in user }

  describe "GET /settings/api_tokens" do
    it "renders the translated token management page" do
      get api_tokens_path

      expect(response).to have_http_status(:ok)
      expect(response.body).to include(I18n.t("api_tokens.index.title"))
      expect(response.body).to include(I18n.t("api_tokens.index.name_placeholder"))
      expect(response.body).to include(I18n.t("api_tokens.index.create"))
    end

    it "renders translated metadata and actions for existing tokens" do
      token = create(:api_token, user: user)

      get api_tokens_path

      expect(response.body).to include(I18n.t("activerecord.attributes.api_token.name"))
      expect(response.body).to include(I18n.t("activerecord.attributes.api_token.created_at"))
      expect(response.body).to include(I18n.t("activerecord.attributes.api_token.last_used_at"))
      expect(response.body).to include(I18n.t("api_tokens.index.never"))
      expect(response.body).to include(
        I18n.t("api_tokens.index.revoke_named", name: token.name)
      )
    end
  end

  describe "POST /settings/api_tokens" do
    it "shows the translated creation notice and raw token once" do
      post api_tokens_path, params: { api_token: { name: "Local development" } }

      expect(response).to redirect_to(api_tokens_path)
      follow_redirect!
      expect(response.body).to include(I18n.t("api_tokens.create.created"))
      expect(response.body).to include("listo_")
    end

    it "renders the form when the token name is invalid" do
      post api_tokens_path, params: { api_token: { name: "" } }

      expect(response).to have_http_status(:unprocessable_content)
      expect(response.body).to include(I18n.t("api_tokens.index.title"))
    end
  end

  describe "DELETE /settings/api_tokens/:id" do
    it "shows the translated revocation notice" do
      token = create(:api_token, user: user)

      delete api_token_path(token)

      expect(response).to redirect_to(api_tokens_path)
      follow_redirect!
      expect(response.body).to include(I18n.t("api_tokens.destroy.revoked"))
    end
  end
end
