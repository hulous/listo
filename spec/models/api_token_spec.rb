require "rails_helper"

RSpec.describe ApiToken, type: :model do
  subject(:api_token) { build(:api_token, user: user) }

  let(:user) { create(:user) }

  describe "associations and validations" do
    it { is_expected.to belong_to(:user) }
    it { is_expected.to validate_presence_of(:name) }
    it { is_expected.to validate_length_of(:name).is_at_most(50) }

    it "normalizes the name" do
      api_token.name = "  build server  "

      expect(api_token).to be_valid
      expect(api_token.name).to eq("build server")
    end
  end

  describe "token generation" do
    it "generates a prefixed raw token and stores only its digest" do
      api_token.save!

      expect(api_token.raw_token).to start_with(ApiToken::PREFIX)
      expect(api_token.raw_token.length).to eq(ApiToken::PREFIX.length + 32)
      expect(api_token.token_digest).to eq(ApiToken.digest(api_token.raw_token))
      expect(api_token.token_digest).not_to include(api_token.raw_token)
    end
  end

  describe ".authenticate" do
    it "returns the token for a valid raw token" do
      api_token.save!

      expect(described_class.authenticate(api_token.raw_token)).to eq(api_token)
    end

    it "returns nil for blank, malformed, or unknown tokens" do
      api_token.save!

      expect(described_class.authenticate(nil)).to be_nil
      expect(described_class.authenticate("")).to be_nil
      expect(described_class.authenticate("invalid_token")).to be_nil
      expect(described_class.authenticate("#{ApiToken::PREFIX}unknown")).to be_nil
    end

    it "records the token usage" do
      api_token.save!

      expect { described_class.authenticate(api_token.raw_token) }.
        to change { api_token.reload.last_used_at }.from(nil)
    end
  end

  describe "#record_use" do
    it "does not update usage more than once per minute" do
      api_token.save!
      first_use = 30.seconds.ago
      api_token.update_column(:last_used_at, first_use)

      expect { api_token.record_use }.not_to change { api_token.reload.last_used_at }
    end

    it "updates usage after one minute" do
      api_token.save!
      api_token.update_column(:last_used_at, 2.minutes.ago)

      expect { api_token.record_use }.
        to change { api_token.reload.last_used_at }
    end
  end
end
