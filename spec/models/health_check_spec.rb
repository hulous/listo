require "rails_helper"

RSpec.describe HealthCheck, type: :model do
  describe ".database_ok?" do
    let(:connection) { instance_double(ActiveRecord::ConnectionAdapters::PostgreSQLAdapter) }

    before do
      allow(ActiveRecord::Base).to receive(:connection).and_return(connection)
    end

    it "returns true when the database responds with one" do
      allow(connection).to receive(:select_value).with("SELECT 1").and_return(1)

      expect(described_class.database_ok?).to be(true)
    end

    it "returns false when the database responds with another value" do
      allow(connection).to receive(:select_value).with("SELECT 1").and_return("1")

      expect(described_class.database_ok?).to be(false)
    end

    it "returns false when the database check raises an error" do
      allow(connection).to receive(:select_value).with("SELECT 1").and_raise(StandardError)

      expect(described_class.database_ok?).to be(false)
    end
  end
end
