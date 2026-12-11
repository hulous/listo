require "rails_helper"

RSpec.describe "Lists", type: :request do
  include Devise::Test::IntegrationHelpers

  let(:user) { create(:user) }

  before { sign_in user }

  describe "GET /lists" do
    it "lists the current user's lists alphabetically" do
      owned_list = create(:list, owner: user, name: "Apple")
      create(:list, owner: user, name: "Zebra")
      create(:list, name: "Other user's list")

      get lists_path

      expect(response).to have_http_status(:ok)
      expect(response.body).to include(owned_list.name)
      expect(response.body).not_to include("Other user's list")
    end
  end

  describe "POST /lists" do
    it "creates a list for the current user" do
      expect {
        post lists_path, params: { list: { name: "Errands" } }
      }.to change(List, :count).by(1)

      expect(response).to redirect_to(list_path(List.last))
      expect(List.last.owner).to eq(user)
    end

    it "renders the form when the list is invalid" do
      post lists_path, params: { list: { name: "" } }

      expect(response).to have_http_status(:unprocessable_content)
      expect(response.body).to include("Name can&#39;t be blank")
    end
  end

  describe "GET /lists/:id" do
    it "shows an owned list" do
      list = create(:list, owner: user)

      get list_path(list)

      expect(response).to have_http_status(:ok)
      expect(response.body).to include(list.name)
    end
  end

  describe "GET /lists/new" do
    it "renders the new list form" do
      get new_list_path

      expect(response).to have_http_status(:ok)
      expect(response.body).to include("New list")
    end
  end

  describe "GET /lists/:id/edit" do
    it "renders the edit list form" do
      list = create(:list, owner: user)

      get edit_list_path(list)

      expect(response).to have_http_status(:ok)
      expect(response.body).to include("Edit list")
    end
  end

  describe "PATCH /lists/:id" do
    it "updates an owned list" do
      list = create(:list, owner: user)

      patch list_path(list), params: { list: { name: "Updated" } }

      expect(response).to redirect_to(list_path(list))
      expect(list.reload.name).to eq("Updated")
    end

    it "renders the form when the list is invalid" do
      list = create(:list, owner: user)

      patch list_path(list), params: { list: { name: "" } }

      expect(response).to have_http_status(:unprocessable_content)
      expect(response.body).to include("Name can&#39;t be blank")
    end
  end

  describe "DELETE /lists/:id" do
    it "deletes an owned list" do
      list = create(:list, owner: user)

      expect {
        delete list_path(list)
      }.to change(List, :count).by(-1)

      expect(response).to redirect_to(lists_path)
    end

    it "does not delete another user's list" do
      list = create(:list)

      expect {
        delete list_path(list)
      }.not_to change(List, :count)

      expect(response).to have_http_status(:not_found)
    end
  end
end
