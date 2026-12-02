require 'rails_helper'

RSpec.describe List, type: :model do
  subject(:list) { build(:list) }

  describe "associations" do
    it "belongs to an owner" do
      association = described_class.reflect_on_association(:owner)

      expect(association.macro).to eq(:belongs_to)
      expect(association.class_name).to eq("User")
      expect(association.inverse_of.name).to eq(:owned_lists)
    end
  end

  describe "validations" do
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
      create(:list, owner: list.owner, name: list.name)

      expect(list).not_to be_valid
      expect(list.errors[:name]).to be_present
    end

    it "allows the same name for different owners" do
      create(:list, name: list.name)

      expect(list).to be_valid
    end
  end

  describe ".alphabetical" do
    it "orders lists by name" do
      create(:list, owner: list.owner, name: "Zebra")
      first = create(:list, owner: list.owner, name: "Apple")

      expect(described_class.alphabetical.first).to eq(first)
    end
  end
end
