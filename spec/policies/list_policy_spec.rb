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
    expect(policy.manage_members?).to be(true)
  end

  it "denies another user access" do
    other_user_policy = described_class.new(create(:user), list)

    expect(other_user_policy.index?).to be(true)
    expect(other_user_policy.show?).to be(false)
    expect(other_user_policy.create?).to be(true)
    expect(other_user_policy.update?).to be(false)
    expect(other_user_policy.destroy?).to be(false)
    expect(other_user_policy.manage_tasks?).to be(false)
    expect(other_user_policy.manage_members?).to be(false)
  end

  it "denies an unauthenticated user access" do
    unauthenticated_policy = described_class.new(nil, list)

    expect(unauthenticated_policy.show?).to be(false)
    expect(unauthenticated_policy.manage_tasks?).to be(false)
  end

  it "allows an editor to view and manage tasks but not manage the list" do
    editor = create(:user)
    create(:list_membership, list: list, user: editor, role: :editor)
    editor_policy = described_class.new(editor, list)

    expect(editor_policy.show?).to be(true)
    expect(editor_policy.manage_tasks?).to be(true)
    expect(editor_policy.manage_members?).to be(false)
    expect(editor_policy.update?).to be(false)
    expect(editor_policy.destroy?).to be(false)
  end

  it "allows a viewer to view the list but not manage it" do
    viewer = create(:user)
    create(:list_membership, list: list, user: viewer, role: :viewer)
    viewer_policy = described_class.new(viewer, list)

    expect(viewer_policy.show?).to be(true)
    expect(viewer_policy.manage_tasks?).to be(false)
    expect(viewer_policy.manage_members?).to be(false)
    expect(viewer_policy.update?).to be(false)
    expect(viewer_policy.destroy?).to be(false)
  end

  describe "Scope" do
    subject(:resolved_scope) { described_class::Scope.new(user, List.all).resolve }

    let!(:owned_list) { create(:list, owner: user) }
    let!(:editor_list) { create(:list).tap { |list| create(:list_membership, list: list, user: user, role: :editor) } }
    let!(:viewer_list) { create(:list).tap { |list| create(:list_membership, list: list, user: user, role: :viewer) } }
    let!(:other_list) { create(:list) }

    it "returns owned and shared lists" do
      expect(resolved_scope).to contain_exactly(owned_list, editor_list, viewer_list)
    end
  end
end
