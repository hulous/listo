require "rails_helper"

RSpec.describe "db/seeds.rb" do
  let(:seed_file) { Rails.root.join("db/seeds.rb") }

  def run_seeds
    load seed_file
  end

  it "does nothing in production" do
    allow(Rails).to receive(:env).and_return(ActiveSupport::EnvironmentInquirer.new("production"))

    expect { run_seeds }.not_to change(User, :count)
  end

  it "creates the demo users, lists, tasks, tags, and membership" do
    expect { run_seeds }.to output(/Seeded: sign in as ada@example.com or grace@example.com/).to_stdout

    ada = User.find_by!(email: "ada@example.com")
    grace = User.find_by!(email: "grace@example.com")
    groceries = ada.owned_lists.find_by!(name: "Groceries")
    work = ada.owned_lists.find_by!(name: "Work")

    expect(ada).to be_valid_password("correct horse battery")
    expect(grace).to be_valid_password("correct horse battery")
    expect(grace.locale).to eq("fr")
    expect(groceries.tasks.pluck(:title)).to contain_exactly("Milk", "Sourdough bread", "Oranges")
    expect(groceries.tasks.find_by!(title: "Milk")).to have_attributes(priority: "high", tag_list: "dairy")
    expect(groceries.tasks.find_by!(title: "Sourdough bread")).to have_attributes(
      due_on: Date.tomorrow,
      tag_list: "bakery"
    )
    expect(groceries.tasks.find_by!(title: "Oranges")).to have_attributes(notes: "The juicy ones", tag_list: "fruit")
    expect(work.tasks.pluck(:title)).to contain_exactly("Prepare the quarterly review", "Book the team offsite")
    expect(work.tasks.find_by!(title: "Prepare the quarterly review")).to have_attributes(
      due_on: Date.current + 3,
      priority: "high"
    )
    expect(work.tasks.find_by!(title: "Book the team offsite")).to be_completed
    expect(groceries.memberships.find_by!(user: grace).role).to eq("editor")
  end

  it "is safe to run repeatedly" do
    run_seeds

    expect { run_seeds }.not_to change { [ User.count, List.count, Task.count, ListMembership.count, Tag.count, Tagging.count ] }
  end
end
