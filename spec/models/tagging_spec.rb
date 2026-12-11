require "rails_helper"

RSpec.describe Tagging, type: :model do
  subject(:tagging) { build(:tagging) }

  describe "associations" do
    it { is_expected.to belong_to(:task) }
    it { is_expected.to belong_to(:tag) }
  end

  it "is valid with a task and tag from the same list" do
    expect(tagging).to be_valid
  end
end
