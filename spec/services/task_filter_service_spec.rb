require "rails_helper"

RSpec.describe TaskFilterService do
  let(:scope) { double("task scope") }

  describe ".from_params" do
    it "builds a filter from the supported nested parameters and ignores unknown keys" do
      params = ActionController::Parameters.new(
        filter: { q: "groceries", status: "done", ignored: "value" }
      )

      filter = described_class.from_params(params)

      expect(filter).to have_attributes(q: "groceries", status: "done", due: "any")
      expect(filter.to_params).to eq(q: "groceries", status: "done")
    end

    it "omits default values when serializing an unfiltered filter" do
      expect(described_class.new.to_params).to eq({})
    end

    it "preserves a non-default due selection when serializing parameters" do
      expect(described_class.new(due: "today").to_params).to eq(due: "today")
    end
  end

  describe "#active?" do
    it "reports an unfiltered instance as inactive" do
      expect(described_class.new).not_to be_active
    end

    it "reports a filter as active when search, tag, status, or due narrows the list" do
      expect(described_class.new(tag: "work")).to be_active
      expect(described_class.new(status: "open")).to be_active
      expect(described_class.new(due: "today")).to be_active
    end
  end

  describe "#call" do
    it "applies search, tag, status, and due filters in that order" do
      filtered = double("filtered scope")
      expect(scope).to receive(:search).with("groceries").and_return(filtered)
      expect(filtered).to receive(:tagged_with).with("work").and_return(filtered)
      expect(filtered).to receive(:done).and_return(filtered)
      expect(filtered).to receive(:where).with(due_on: Date.new(2026, 12, 6)).and_return(:result)

      filter = described_class.new(q: "groceries", tag: "work", status: "done", due: "today")

      expect(filter.call(scope, today: Date.new(2026, 12, 6))).to eq(:result)
    end

    it "selects incomplete tasks due before today for the overdue option" do
      incomplete = double("incomplete scope")
      expect(scope).to receive(:incomplete).and_return(incomplete)
      expect(incomplete).to receive(:where).with(due_on: ...(Date.new(2026, 12, 6))).and_return(:result)

      expect(described_class.new(due: "overdue").call(scope, today: Date.new(2026, 12, 6))).to eq(:result)
    end

    it "selects incomplete tasks due from today through the end of the current week" do
      open_scope = double("open scope")
      expect(scope).to receive(:incomplete).and_return(open_scope)
      expect(open_scope).to receive(:where).with(
        due_on: Date.new(2026, 12, 6)..Date.new(2026, 12, 6).end_of_week
      ).and_return(:result)

      expect(
        described_class.new(status: "open", due: "week").call(
          scope, today: Date.new(2026, 12, 6)
        )
      ).to eq(:result)
    end

    it "selects tasks that do not have a due date for the none option" do
      expect(scope).to receive(:where).with(due_on: nil).and_return(:result)

      expect(described_class.new(due: "none").call(scope)).to eq(:result)
    end

    it "returns the original scope when no filters are selected" do
      expect(described_class.new.call(scope)).to eq(scope)
    end
  end
end
