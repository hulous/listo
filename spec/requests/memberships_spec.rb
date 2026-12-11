require "rails_helper"

RSpec.describe "List memberships", type: :request do
  include Devise::Test::IntegrationHelpers

  let(:owner) { create(:user) }
  let(:member) { create(:user) }
  let(:list) { create(:list, owner: owner) }

  before { sign_in owner }

  describe "POST /lists/:list_id/memberships" do
    it "adds an existing user by email" do
      expect {
        post list_memberships_path(list),
          params: { membership: { email: member.email, role: "editor" } }
      }.to change(list.memberships, :count).by(1)

      expect(response).to redirect_to(list_path(list))
      expect(list.memberships.last).to have_attributes(user: member, role: "editor")
    end

  end

  describe "PATCH /lists/:list_id/memberships/:id" do
    it "updates a member's role" do
      membership = create(:list_membership, list: list, user: member, role: :viewer)

      patch list_membership_path(list, membership),
        params: { membership: { role: "editor" } }

      expect(response).to redirect_to(list_path(list))
      expect(membership.reload).to be_editor
    end
  end

  describe "DELETE /lists/:list_id/memberships/:id" do
    it "removes a member" do
      membership = create(:list_membership, list: list, user: member)

      expect {
        delete list_membership_path(list, membership)
      }.to change(ListMembership, :count).by(-1)

      expect(response).to redirect_to(list_path(list))
    end

    it "redirects a member to their lists when they leave" do
      membership = create(:list_membership, list: list, user: member)
      sign_out owner
      sign_in member

      delete list_membership_path(list, membership)

      expect(response).to redirect_to(lists_path)
      expect(response).to have_http_status(:see_other)
    end
  end

  it "does not allow a member to manage memberships" do
    sign_out owner
    sign_in member

    post list_memberships_path(list),
      params: { membership: { email: create(:user).email } }

    expect(response).to have_http_status(:not_found)
  end
end
