require "rails_helper"

RSpec.describe ApplicationPolicy do
  subject(:policy) { described_class.new(user, record) }

  let(:user) { create(:user) }
  let(:record) { build(:list, owner: user) }

  it "denies all actions by default" do
    expect(policy.index?).to be(false)
    expect(policy.show?).to be(false)
    expect(policy.create?).to be(false)
    expect(policy.new?).to be(false)
    expect(policy.update?).to be(false)
    expect(policy.edit?).to be(false)
    expect(policy.destroy?).to be(false)
  end

  describe "Scope" do
    subject(:scope) { described_class::Scope.new(user, List.all) }

    it "requires a resolve implementation" do
      expect { scope.resolve }.to raise_error(
        NoMethodError,
        "You must define #resolve in ApplicationPolicy::Scope"
      )
    end
  end
end
