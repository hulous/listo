require 'rails_helper'

RSpec.describe "Unsubscribes", type: :request do
  describe "GET /show" do
    it "returns http success" do
      get "/unsubscribes/show"
      expect(response).to have_http_status(:success)
    end
  end

  describe "GET /create" do
    it "returns http success" do
      get "/unsubscribes/create"
      expect(response).to have_http_status(:success)
    end
  end

end
