require 'rails_helper'

RSpec.describe Tagging, type: :model do
  subject(:tagging) { build(:tagging) }

  describe "associations" do
    it { is_expected.to belong_to(:task) }
    it { is_expected.to belong_to(:tag) }
  end
end
