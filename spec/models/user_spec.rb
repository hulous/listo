require 'rails_helper'

RSpec.describe User, type: :model do
  subject(:user) { build(:user) }

  describe "database" do
    it { is_expected.to have_db_column(:email).of_type(:string).with_options(null: false, default: "") }
    it { is_expected.to have_db_column(:encrypted_password).of_type(:string).with_options(null: false, default: "") }
    it { is_expected.to have_db_index(:email).unique }
  end

  describe "Devise modules" do
    it "supports the authentication features used by the application" do
      expect(described_class.devise_modules).to include(
        :database_authenticatable,
        :registerable,
        :recoverable,
        :rememberable,
        :validatable
      )
    end
  end

  describe "associations" do
    it { is_expected.to have_many(:owned_lists).class_name("List").with_foreign_key("owner_id").inverse_of(:owner).dependent(:destroy) }
    it { is_expected.to have_many(:list_memberships).dependent(:delete_all) }
    it { is_expected.to have_many(:shared_lists).through(:list_memberships).source(:list) }
    it { is_expected.to have_many(:api_tokens).dependent(:delete_all) }

    it "destroys owned lists when destroyed" do
      user.save!
      create(:list, owner: user)

      expect { user.destroy! }.to change(List, :count).by(-1)
    end

    describe ".with_reminders" do
      it "returns users with reminders enabled" do
        enabled = create(:user, reminders_enabled: true)
        disabled = create(:user, reminders_enabled: false)

        expect(described_class.where(id: [ enabled.id, disabled.id ]).with_reminders).to contain_exactly(enabled)
      end
    end

    describe "#remindable_tasks" do
      it "returns incomplete tasks due today from owned and editable lists" do
        owned_list = create(:list, owner: user)
        edited_list = create(:list)
        create(:list_membership, list: edited_list, user: user, role: :editor)
        viewer_list = create(:list)

        owned_task = create(:task, list: owned_list, due_on: Date.current, completed: false)
        edited_task = create(:task, list: edited_list, due_on: Date.current, completed: false)
        create(:task, list: viewer_list, due_on: Date.current, completed: false)
        create(:task, list: owned_list, due_on: Date.current, completed: true)
        create(:task, list: owned_list, due_on: Date.current + 1.day, completed: false)

        expect(user.remindable_tasks(Date.current)).to contain_exactly(owned_task, edited_task)
      end
    end
  end

  describe "validations" do
    it { is_expected.to validate_presence_of(:email) }
    it { is_expected.to validate_uniqueness_of(:email).case_insensitive }

    it "rejects invalid email addresses" do
      user.email = FFaker::Lorem.word

      expect(user).not_to be_valid
      expect(user.errors[:email]).to include("is invalid")
    end

    it "is valid with a unique email and password" do
      expect(user).to be_valid
    end

    it "requires an email" do
      user.email = nil

      expect(user).not_to be_valid
      expect(user.errors[:email]).to include("can't be blank")
    end

    it "requires a valid email format" do
      user.email = FFaker::Lorem.word

      expect(user).not_to be_valid
      expect(user.errors[:email]).to be_present
    end

    it "requires a unique email" do
      create(:user, email: user.email)

      expect(user).not_to be_valid
      expect(user.errors[:email]).to be_present
    end

    it "requires a password when creating a user" do
      user.password = nil

      expect(user).not_to be_valid
      expect(user.errors[:password]).to include("can't be blank")
    end

    it "rejects passwords shorter than six characters" do
      user.password = "short"

      expect(user).not_to be_valid
      expect(user.errors[:password]).to be_present
    end
  end

  describe "unsubscribe tokens" do
    it "becomes invalid after reminders are disabled" do
      user.save!
      token = user.generate_token_for(:unsubscribe)

      user.update!(reminders_enabled: false)

      expect(User.find_by_token_for(:unsubscribe, token)).to be_nil
    end
  end

  describe "authentication" do
    it "authenticates with the correct password" do
      user.save!

      expect(user).to be_valid_password("password")
    end

    it "does not authenticate with an incorrect password" do
      user.save!

      expect(user).not_to be_valid_password("incorrect")
    end
  end
end
