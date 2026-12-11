require "rails_helper"

# The permission table from chapter 9, verified request by request:
# for each endpoint and each kind of user, the expected HTTP status.
# ok / see_other / found = allowed; not_found = denied without revealing anything.
RSpec.describe "Access matrix", type: :request do
  include Devise::Test::IntegrationHelpers

  let(:owner) { create(:user) }
  let(:list) { create(:list, owner: owner) }
  let!(:task) { create(:task, list: list) }
  let(:users) do
    {
      owner: owner,
      editor: create(:list_membership, :editor, list: list).user,
      viewer: create(:list_membership, list: list).user,
      stranger: create(:user)
    }
  end

  MATRIX = {
    "GET /lists/:id" => { owner: :ok, editor: :ok, viewer: :ok, stranger: :not_found },
    "GET /lists/:id/edit" => { owner: :ok, editor: :not_found, viewer: :not_found, stranger: :not_found },
    "PATCH /lists/:id" => { owner: :found, editor: :not_found, viewer: :not_found, stranger: :not_found },
    "DELETE /lists/:id" => { owner: :found, editor: :not_found, viewer: :not_found, stranger: :not_found },
    "GET /lists/:id/memberships" => { owner: :not_found, editor: :not_found, viewer: :not_found, stranger: :not_found },
    "POST /lists/:id/tasks" => { owner: :found, editor: :found, viewer: :not_found, stranger: :not_found },
    "GET /lists/:id/tasks/:id/edit" => { owner: :ok, editor: :ok, viewer: :not_found, stranger: :not_found },
    "PATCH /lists/:id/tasks/:id" => { owner: :found, editor: :found, viewer: :not_found, stranger: :not_found },
    "PATCH /lists/:id/tasks/:id/toggle" => { owner: :found, editor: :found, viewer: :not_found, stranger: :not_found },
    "PATCH /lists/:id/tasks/:id/move" => { owner: :see_other, editor: :see_other, viewer: :not_found, stranger: :not_found },
    "DELETE /lists/:id/tasks/:id" => { owner: :found, editor: :found, viewer: :not_found, stranger: :not_found }
  }.freeze

  let(:requests) do
    {
      "GET /lists/:id" => -> { get list_path(list) },
      "GET /lists/:id/edit" => -> { get edit_list_path(list) },
      "PATCH /lists/:id" => -> { patch list_path(list), params: { list: { name: "Renamed" } } },
      "DELETE /lists/:id" => -> { delete list_path(list) },
      "GET /lists/:id/memberships" => -> { get list_memberships_path(list) },
      "POST /lists/:id/tasks" => -> { post list_tasks_path(list), params: { task: { title: "New" } } },
      "GET /lists/:id/tasks/:id/edit" => -> { get edit_list_task_path(list, task) },
      "PATCH /lists/:id/tasks/:id" => -> { patch list_task_path(list, task), params: { task: { title: "Changed" } } },
      "PATCH /lists/:id/tasks/:id/toggle" => -> { patch toggle_list_task_path(list, task) },
      "PATCH /lists/:id/tasks/:id/move" => -> { patch move_list_task_path(list, task, direction: "down") },
      "DELETE /lists/:id/tasks/:id" => -> { delete list_task_path(list, task) }
    }
  end

  MATRIX.each do |endpoint, expectations|
    describe endpoint do
      let(:perform) { requests.fetch(endpoint) }

      expectations.each do |role, status|
        it_behaves_like "an endpoint", as: role, expect: status
      end
    end
  end

  it "leaves the data untouched after every denied request" do
    snapshot = -> { [ list.reload.attributes, task.reload.attributes, List.count, Task.count ] }
    before = snapshot.call

    %i[viewer stranger].each do |role|
      sign_in users.fetch(role)
      requests.except("GET /lists/:id", "GET /lists/:id/edit", "GET /lists/:id/tasks/:id/edit",
                      "GET /lists/:id/memberships").each_value(&:call)
    end

    expect(snapshot.call).to eq(before)
  end
end
