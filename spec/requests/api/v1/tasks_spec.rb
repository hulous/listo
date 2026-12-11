require "rails_helper"

RSpec.describe "API v1 tasks", type: :request do
  let(:user) { create(:user) }
  let(:list) { create(:list, owner: user) }
  let(:headers) { auth_headers(user) }

  describe "GET /api/v1/lists/:list_id/tasks" do
    it "returns ordered tasks and supports status filtering" do
      create(:task, list: list, title: "Open", completed: false, position: 1)
      create(:task, list: list, title: "Done", completed: true, position: 2)

      get api_v1_list_tasks_path(list),
        params: { filter: { status: "open" } },
        headers: headers

      expect(response).to have_http_status(:ok)
      expect(json["data"].pluck("title")).to eq([ "Open" ])
      expect(json["meta"]).to include("page" => 1)
    end
  end

  describe "POST /api/v1/lists/:list_id/tasks" do
    it "creates a task in the list" do
      expect {
        post api_v1_list_tasks_path(list),
          params: { task: { title: "Buy groceries", priority: "high" } },
          headers: headers
      }.to change(Task, :count).by(1)

      expect(response).to have_http_status(:created)
      expect(json.dig("data", "title")).to eq("Buy groceries")
      expect(Task.last).to have_attributes(list: list, priority: "high")
    end
  end

  describe "PATCH /api/v1/lists/:list_id/tasks/:id" do
    it "updates a task" do
      task = create(:task, list: list)

      patch api_v1_list_task_path(list, task),
        params: { task: { title: "Updated" } },
        headers: headers

      expect(response).to have_http_status(:ok)
      expect(json.dig("data", "title")).to eq("Updated")
    end
  end

  describe "DELETE /api/v1/lists/:list_id/tasks/:id" do
    it "deletes a task" do
      task = create(:task, list: list)

      expect {
        delete api_v1_list_task_path(list, task), headers: headers
      }.to change(Task, :count).by(-1)

      expect(response).to have_http_status(:no_content)
    end
  end

  it "does not expose tasks from another user's list" do
    other_list = create(:list)
    task = create(:task, list: other_list)

    get api_v1_list_task_path(other_list, task), headers: headers

    expect(response).to have_http_status(:not_found)
    expect(json).to include("error" => "not_found")
  end
end
