require "rails_helper"

RSpec.describe "API v1 authentication", type: :request do
  let(:user) { create(:user) }

  describe "requests without credentials" do
    it "returns 401 with an unauthorized error" do
      get api_v1_lists_path

      expect(response).to have_http_status(:unauthorized)
      expect(json).to eq("error" => "unauthorized")
      expect(response.headers["WWW-Authenticate"]).to include('realm="Listo API"')
    end
  end

  describe "requests with invalid credentials" do
    it "rejects a malformed token" do
      get api_v1_lists_path, headers: { "Authorization" => "Bearer invalid" }

      expect(response).to have_http_status(:unauthorized)
      expect(json).to eq("error" => "unauthorized")
    end

    it "rejects an unknown token with the expected prefix" do
      get api_v1_lists_path,
        headers: { "Authorization" => "Bearer #{ApiToken::PREFIX}unknown" }

      expect(response).to have_http_status(:unauthorized)
      expect(json).to eq("error" => "unauthorized")
    end
  end

  describe "requests with valid credentials" do
    it "authenticates the token owner" do
      token = create(:api_token, user: user)
      create(:list, owner: user, name: "Visible")

      get api_v1_lists_path,
        headers: { "Authorization" => "Bearer #{token.raw_token}" }

      expect(response).to have_http_status(:ok)
      expect(json["data"].pluck("name")).to contain_exactly("Visible")
    end
  end
end
