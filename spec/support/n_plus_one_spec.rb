require "rails_helper"

# The number of queries for a page must not grow with the number of rows.
RSpec.describe "Query counts", type: :request do
  include Devise::Test::IntegrationHelpers

  let(:owner) { create(:user) }
  let(:viewer) { create(:user) }
  let(:list) { create(:list, owner: owner) }

  before { create(:list_membership, list: list, user: viewer) }

  def add_tasks(count)
    create_list(:task, count, list: list).each_with_index do |task, i|
      task.update!(tag_list: "tag#{i}, common")
    end
  end

  it "renders a list page with a constant number of queries" do
    sign_in viewer
    add_tasks(2)
    get list_path(list) # warm up (first request loads translations, etc.)
    few = count_queries { get list_path(list) }

    add_tasks(18)
    many = count_queries { get list_path(list) }

    expect(many).to eq(few)
  end

  it "renders the lists index with a constant number of queries" do
    sign_in viewer
    get lists_path
    few = count_queries { get lists_path }

    create_list(:list_membership, 10, user: viewer)
    many = count_queries { get lists_path }

    expect(many).to eq(few)
  end

  it "serves the API list index with a constant number of queries" do
    headers = auth_headers(viewer)
    get api_v1_lists_path, headers: headers
    few = count_queries { get api_v1_lists_path, headers: headers }

    create_list(:list_membership, 10, user: viewer)
    many = count_queries { get api_v1_lists_path, headers: headers }

    expect(many).to eq(few)
  end
end
