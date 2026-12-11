require "rails_helper"

RSpec.describe Tag, type: :model do
  subject(:tag) { build(:tag) }

  describe "database" do
    it { is_expected.to have_db_column(:list_id).of_type(:integer).with_options(null: false) }
    it { is_expected.to have_db_column(:name).of_type(:string) }
  end

  describe "associations" do
    it { is_expected.to belong_to(:list) }
  end

  describe "normalization" do
    it "squishes whitespace and downcases the name" do
      tag.name = "  Work   Projects  "

      expect(tag.name).to eq("work projects")
    end
  end

  describe "validations" do
    it { is_expected.to validate_presence_of(:name) }
    it { is_expected.to validate_length_of(:name).is_at_most(30) }

    it "is valid with a name and list" do
      expect(tag).to be_valid
    end
  end

  describe ".alphabetical" do
    it "orders tags by name" do
      zeta = create(:tag, name: "Zeta")
      alpha = create(:tag, name: "Alpha")

      expect(described_class.where(id: [ zeta.id, alpha.id ]).alphabetical).to eq([ alpha, zeta ])
    end
  end
end
