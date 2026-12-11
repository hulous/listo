require "rails_helper"

RSpec.describe TaskFilterService do
  let(:scope) { double("task scope") }

  describe ".from_params" do
    it "builds a filter from permitted filter parameters" do
      params = ActionController::Parameters.new(
        filter: { q: "groceries", status: "done", ignored: "value" }
      )

      filter = described_class.from_params(params)

      expect(filter).to have_attributes(q: "groceries", status: "done", due: "any")
      expect(filter.to_params).to eq(q: "groceries", status: "done")
    end
  end

  describe "#active?" do
    it "is inactive for default filters" do
      expect(described_class.new).not_to be_active
    end

    it "is active when any filter narrows the list" do
      expect(described_class.new(tag: "work")).to be_active
      expect(described_class.new(status: "open")).to be_active
      expect(described_class.new(due: "today")).to be_active
    end
  end

  describe "#call" do
    it "applies search, tag, status, and due filters in sequence" do
      filtered = double("filtered scope")
      expect(scope).to receive(:search).with("groceries").and_return(filtered)
      expect(filtered).to receive(:tagged_with).with("work").and_return(filtered)
      expect(filtered).to receive(:done).and_return(filtered)
      expect(filtered).to receive(:where).with(due_on: Date.new(2026, 12, 6)).and_return(:result)

      filter = described_class.new(q: "groceries", tag: "work", status: "done", due: "today")

      expect(filter.call(scope, today: Date.new(2026, 12, 6))).to eq(:result)
    end

    it "filters overdue tasks as incomplete tasks before today" do
      incomplete = double("incomplete scope")
      expect(scope).to receive(:incomplete).and_return(incomplete)
      expect(incomplete).to receive(:where).with(due_on: ...(Date.new(2026, 12, 6))).and_return(:result)

      expect(described_class.new(due: "overdue").call(scope, today: Date.new(2026, 12, 6))).to eq(:result)
    end
  end
end
