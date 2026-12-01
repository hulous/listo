require 'rails_helper'

RSpec.describe User, type: :model do
  subject(:user) { build(:user) }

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

  describe "validations" do
    it "is valid with a unique email and password" do
      expect(user).to be_valid
    end

    it "requires an email" do
      user.email = nil

      expect(user).not_to be_valid
      expect(user.errors[:email]).to include("can't be blank")
    end

    it "requires a valid email format" do
      user.email = "not-an-email"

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
