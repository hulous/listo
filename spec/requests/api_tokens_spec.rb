require 'rails_helper'

RSpec.describe "ApiTokens", type: :request do
  describe "GET /index" do
    it "returns http success" do
      get "/api_tokens/index"
      expect(response).to have_http_status(:success)
    end
  end

  describe "GET /create" do
    it "returns http success" do
      get "/api_tokens/create"
      expect(response).to have_http_status(:success)
    end
  end

  describe "GET /destroy" do
    it "returns http success" do
      get "/api_tokens/destroy"
      expect(response).to have_http_status(:success)
    end
  end

end
