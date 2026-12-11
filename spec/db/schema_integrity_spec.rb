require "rails_helper"

# Structural checks on the real database schema. They catch the classic
# mistakes of a hurried migration: a reference without a foreign key,
# a foreign key without an index, a nullable reference.
RSpec.describe "Database schema integrity" do
  let(:connection) { ActiveRecord::Base.connection }
  let(:tables) { connection.tables - %w[schema_migrations ar_internal_metadata] }

  def reference_columns(table)
    connection.columns(table).select { |c| c.name.end_with?("_id") }
  end

  # The first column of an index, for plain and expression indexes alike.
  def leading_columns(table)
    connection.indexes(table).map do |index|
      columns = index.columns
      (columns.is_a?(String) ? columns.split(",").first : columns.first).to_s.strip
    end
  end

  it "has a foreign key for every *_id column" do
    missing = tables.flat_map do |table|
      fk_columns = connection.foreign_keys(table).map(&:column)
      reference_columns(table).map(&:name).reject { |col| fk_columns.include?(col) }.map { |col| "#{table}.#{col}" }
    end

    expect(missing).to be_empty
  end

  it "has an index starting with every foreign key column" do
    unindexed = tables.flat_map do |table|
      leading = leading_columns(table)
      connection.foreign_keys(table).map(&:column).reject { |col| leading.include?(col) }.map { |col| "#{table}.#{col}" }
    end

    expect(unindexed).to be_empty
  end

  it "makes every reference column NOT NULL" do
    nullable = tables.flat_map do |table|
      reference_columns(table).select(&:null).map { |c| "#{table}.#{c.name}" }
    end

    expect(nullable).to be_empty
  end

  it "cascades deletes from users down to every dependent row" do
    user = create(:user)
    list = create(:list, owner: user)
    task = create(:task, list: list, tag_list: "home")
    shared_list = create(:list)
    membership = create(:list_membership, list: shared_list, user: user)
    api_token = create(:api_token, user: user)
    tag = task.tags.first
    tagging = task.taggings.first

    # delete (not destroy): skips Active Record callbacks, so only the database acts.
    user.delete

    expect(User.exists?(user.id)).to be(false)
    expect(List.exists?(list.id)).to be(false)
    expect(Task.exists?(task.id)).to be(false)
    expect(Tag.exists?(tag.id)).to be(false)
    expect(Tagging.exists?(tagging.id)).to be(false)
    expect(ListMembership.exists?(membership.id)).to be(false)
    expect(ApiToken.exists?(api_token.id)).to be(false)
    expect(List.exists?(shared_list.id)).to be(true)
  end
end
