require 'rails_helper'

RSpec.describe List, type: :model do
  subject(:list) { build(:list) }

  describe "database" do
    it { is_expected.to have_db_column(:owner_id).of_type(:integer).with_options(null: false) }
    it { is_expected.to have_db_column(:name).of_type(:string).with_options(null: false) }
    it { is_expected.to have_db_index([ :owner_id, :name ]).unique }
  end

  describe "associations" do
    it { is_expected.to belong_to(:owner).class_name("User").inverse_of(:owned_lists) }
  end

  describe "validations" do
    it { is_expected.to validate_presence_of(:name) }
    it { is_expected.to validate_length_of(:name).is_at_most(100) }
    it { is_expected.to validate_uniqueness_of(:name).scoped_to(:owner_id) }

    it "is valid with a name and owner" do
      expect(list).to be_valid
    end

    it "requires a name" do
      list.name = nil

      expect(list).not_to be_valid
      expect(list.errors[:name]).to be_present
    end

    it "rejects names longer than 100 characters" do
      list.name = "a" * 101

      expect(list).not_to be_valid
      expect(list.errors[:name]).to be_present
    end

    it "rejects duplicate names for the same owner" do
      existing_list = create(:list)
      duplicate_list = build(:list, owner: existing_list.owner, name: existing_list.name)

      expect(duplicate_list).not_to be_valid
      expect(duplicate_list.errors[:name]).to be_present
    end

    it "allows the same name for different owners" do
      create(:list, name: list.name)

      expect(list).to be_valid
    end
  end

  describe ".alphabetical" do
    it "orders lists by name" do
      owner = create(:user)
      create(:list, owner: owner, name: "Zebra")
      first = create(:list, owner: owner, name: "Apple")

      expect(owner.owned_lists.alphabetical.first).to eq(first)
    end
  end
end
