require "rails_helper"

RSpec.describe TaskPolicy, type: :policy do
  subject(:policy) { described_class.new(user, task) }

  let(:owner) { create(:user) }
  let(:other_user) { create(:user) }
  let(:list) { create(:list, owner: owner) }
  let(:task) { build(:task, list: list) }

  describe "for the list owner" do
    let(:user) { owner }

    it "allows task management" do
      expect(policy.create?).to be(true)
      expect(policy.update?).to be(true)
      expect(policy.toggle?).to be(true)
      expect(policy.destroy?).to be(true)
    end
  end

  describe "for another user" do
    let(:user) { other_user }

    it "denies task management" do
      expect(policy.create?).to be(false)
      expect(policy.update?).to be(false)
      expect(policy.toggle?).to be(false)
      expect(policy.destroy?).to be(false)
    end
  end
end
