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

  describe "db check" do
    it "returns the role of each kind of user" do
      editor = create(:list_membership, :editor, list: list).user
      viewer = create(:list_membership, list: list).user

      expect(list.role_for(list.owner)).to eq(:owner)
      expect(list.role_for(editor)).to eq(:editor)
      expect(list.role_for(viewer)).to eq(:viewer)
      expect(list.role_for(create(:user))).to be_nil
      expect(list.role_for(nil)).to be_nil
    end

    it "asks the database once per user, however often it is called" do
      viewer = create(:list_membership, list: list).user
      list.reload

      queries = 0
      counter = ->(*, payload) { queries += 1 unless payload[:name] == "SCHEMA" }
      ActiveSupport::Notifications.subscribed(counter, "sql.active_record") do
        5.times { list.role_for(viewer) }
      end

      expect(queries).to eq(1)
    end
  end
end
