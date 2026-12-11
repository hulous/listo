require "rails_helper"

RSpec.describe ListMembership, type: :model do
  subject(:membership) { build(:list_membership) }

  let(:owner) { create(:user) }
  let(:member) { create(:user) }
  let(:list) { create(:list, owner: owner) }

  describe "associations" do
    it { is_expected.to belong_to(:list) }
    it { is_expected.to belong_to(:user).optional }
  end

  describe "role" do
    it { is_expected.to define_enum_for(:role).with_values(viewer: 0, editor: 1).with_default(:viewer) }
  end

  it "finds a user by email when adding a membership" do
    membership = list.memberships.build(email: member.email)

    expect(membership).to be_valid
    expect(membership.user).to eq(member)
  end

  it "rejects an unknown email" do
    membership = list.memberships.build(email: "unknown@example.com")

    expect(membership).not_to be_valid
    expect(membership.errors.details[:email]).to include(error: :unknown_user)
  end

  it "rejects the list owner" do
    membership = list.memberships.build(email: owner.email)

    expect(membership).not_to be_valid
    expect(membership.errors.details[:email]).to include(error: :is_owner)
  end

  it "rejects duplicate members" do
    create(:list_membership, list: list, user: member)
    membership = list.memberships.build(email: member.email)

    expect(membership).not_to be_valid
    expect(membership.errors.details[:user]).to include(a_hash_including(error: :taken))
  end
end
