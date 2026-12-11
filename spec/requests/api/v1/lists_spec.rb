require "rails_helper"

RSpec.describe "API v1 lists", type: :request do
  let(:user) { create(:user) }
  let(:headers) { auth_headers(user) }

  describe "authentication" do
    it "rejects requests without a token" do
      get api_v1_lists_path

      expect(response).to have_http_status(:unauthorized)
      expect(json).to include("error" => "unauthorized")
    end
  end

  describe "GET /api/v1/lists" do
    it "returns the user's owned and shared lists" do
      owned = create(:list, owner: user, name: "Owned")
      shared = create(:list, name: "Shared")
      create(:list_membership, list: shared, user: user)
      create(:list, name: "Hidden")

      get api_v1_lists_path, headers: headers

      expect(response).to have_http_status(:ok)
      expect(json["data"].pluck("id")).to contain_exactly(owned.id, shared.id)
      expect(json["meta"]).to include("page" => 1)
    end
  end

  describe "POST /api/v1/lists" do
    it "creates an owned list" do
      expect {
        post api_v1_lists_path, params: { list: { name: "Errands" } }, headers: headers
      }.to change(List, :count).by(1)

      expect(response).to have_http_status(:created)
      expect(json.dig("data", "name")).to eq("Errands")
      expect(List.last.owner).to eq(user)
    end
  end

  describe "PATCH /api/v1/lists/:id" do
    it "updates an owned list" do
      list = create(:list, owner: user)

      patch api_v1_list_path(list), params: { list: { name: "Updated" } }, headers: headers

      expect(response).to have_http_status(:ok)
      expect(json.dig("data", "name")).to eq("Updated")
    end

    it "does not update another user's list" do
      list = create(:list)

      patch api_v1_list_path(list), params: { list: { name: "Updated" } }, headers: headers

      expect(response).to have_http_status(:not_found)
      expect(list.reload.name).not_to eq("Updated")
    end
  end

  describe "DELETE /api/v1/lists/:id" do
    it "deletes an owned list" do
      list = create(:list, owner: user)

      expect {
        delete api_v1_list_path(list), headers: headers
      }.to change(List, :count).by(-1)

      expect(response).to have_http_status(:no_content)
    end
  end
end
