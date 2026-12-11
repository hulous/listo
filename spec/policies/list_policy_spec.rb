require "rails_helper"

RSpec.describe ListPolicy, type: :policy do
  subject(:policy) { described_class.new(user, list) }

  let(:user) { create(:user) }
  let(:list) { build(:list, owner: user) }

  it "allows the owner to access the list" do
    expect(policy.index?).to be(true)
    expect(policy.show?).to be(true)
    expect(policy.create?).to be(true)
    expect(policy.update?).to be(true)
    expect(policy.destroy?).to be(true)
    expect(policy.manage_tasks?).to be(true)
  end

  it "denies another user access" do
    other_user_policy = described_class.new(create(:user), list)

    expect(other_user_policy.show?).to be(false)
    expect(other_user_policy.create?).to be(true)
    expect(other_user_policy.update?).to be(false)
    expect(other_user_policy.destroy?).to be(false)
    expect(other_user_policy.manage_tasks?).to be(false)
  end

  describe "Scope" do
    subject(:resolved_scope) { described_class::Scope.new(user, List.all).resolve }

    let!(:owned_list) { create(:list, owner: user) }
    let!(:other_list) { create(:list) }

    it "returns only the user's lists" do
      expect(resolved_scope).to contain_exactly(owned_list)
    end
  end
end
