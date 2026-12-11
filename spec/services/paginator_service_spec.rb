require "rails_helper"

RSpec.describe PaginatorService do
  subject(:paginator) { described_class.new(scope, page: page, per_page: 2) }

  let(:scope) { double("scope", limit: limited_scope, count: 5) }
  let(:limited_scope) { double("limited scope") }
  let(:page) { 2 }

  describe "#records" do
    it "limits and offsets the scope for the requested page" do
      expect(scope).to receive(:limit).with(2).and_return(
        double(offset: limited_scope)
      )

      expect(paginator.records).to eq(limited_scope)
    end

    it "memoizes the records relation" do
      expect(scope).to receive(:limit).once.and_return(double(offset: limited_scope))

      expect(paginator.records).to equal(paginator.records)
    end
  end

  it "normalizes invalid pages and calculates the offset" do
    normalized = described_class.new(scope, page: 0, per_page: 2)

    expect(normalized.page).to eq(1)
    expect(normalized.offset).to eq(0)
  end

  describe "navigation" do
    it "exposes previous and next pages when available" do
      expect(paginator).to have_attributes(
        total_count: 5,
        total_pages: 3,
        previous_page: 1,
        next_page: 3,
        many_pages?: true
      )
    end

    it "does not expose navigation outside the page range" do
      last_page = described_class.new(scope, page: 3, per_page: 2)

      expect(last_page.previous_page).to eq(2)
      expect(last_page.next_page).to be_nil
    end

    it "does not expose a previous page on the first page" do
      first_page = described_class.new(scope, page: 1, per_page: 2)

      expect(first_page.previous_page).to be_nil
    end

    it "reports a single page for an empty or short scope" do
      short_scope = double("short scope", limit: limited_scope, count: 1)
      single_page = described_class.new(short_scope, page: 1, per_page: 2)

      expect(single_page).not_to be_many_pages
      expect(single_page.total_pages).to eq(1)
      expect(single_page.next_page).to be_nil
    end
  end
end
