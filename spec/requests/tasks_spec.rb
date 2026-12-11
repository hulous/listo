require "rails_helper"

RSpec.describe "Tasks", type: :request do
  include Devise::Test::IntegrationHelpers

  let(:user) { create(:user) }
  let(:list) { create(:list, owner: user) }

  before { sign_in user }

  describe "POST /lists/:list_id/tasks" do
    it "creates a task in the list" do
      expect {
        post list_tasks_path(list), params: { task: { title: "Buy groceries", priority: "high" } }
      }.to change(Task, :count).by(1)

      expect(response).to redirect_to(list_path(list))
      expect(Task.last).to have_attributes(title: "Buy groceries", priority: "high", list: list)
    end

    it "redirects with validation errors when creation fails" do
      post list_tasks_path(list), params: { task: { title: "" } }

      expect(response).to redirect_to(list_path(list))
      expect(response).to have_http_status(:found)
    end
  end

  describe "GET /lists/:list_id/tasks/:id/edit" do
    it "renders the edit form for an owned task" do
      task = create(:task, list: list)

      get edit_list_task_path(list, task)

      expect(response).to have_http_status(:ok)
    end
  end

  describe "PATCH /lists/:list_id/tasks/:id" do
    it "updates a task" do
      task = create(:task, list: list)

      patch list_task_path(list, task), params: { task: { title: "Updated task" } }

      expect(response).to redirect_to(list_path(list))
      expect(task.reload.title).to eq("Updated task")
    end

    it "renders the edit form when an update fails" do
      task = create(:task, list: list)

      patch list_task_path(list, task), params: { task: { title: "" } }

      expect(response).to have_http_status(:unprocessable_content)
    end
  end

  describe "PATCH /lists/:list_id/tasks/:id/toggle" do
    it "toggles completion" do
      task = create(:task, list: list)

      patch toggle_list_task_path(list, task)

      expect(response).to redirect_to(list_path(list))
      expect(task.reload).to be_completed
    end
  end

  describe "PATCH /lists/:list_id/tasks/:id/move" do
    it "moves a task to the requested position" do
      first = create(:task, list: list, position: 1)
      second = create(:task, list: list, position: 2)

      patch move_list_task_path(list, second),
        params: { position: 1 },
        as: :json

      expect(response).to have_http_status(:no_content)
      expect(second.reload.position).to eq(1)
      expect(first.reload.position).to eq(2)
    end

    it "moves a task up and redirects for HTML requests" do
      first = create(:task, list: list, position: 1)
      second = create(:task, list: list, position: 2)

      patch move_list_task_path(list, second), params: { direction: "up" }

      expect(response).to redirect_to(list_path(list))
      expect(second.reload.position).to eq(1)
      expect(first.reload.position).to eq(2)
    end

    it "moves a task down" do
      first = create(:task, list: list, position: 1)
      second = create(:task, list: list, position: 2)

      patch move_list_task_path(list, first),
        params: { direction: "down" },
        as: :json

      expect(response).to have_http_status(:no_content)
      expect(first.reload.position).to eq(2)
      expect(second.reload.position).to eq(1)
    end
  end

  describe "DELETE /lists/:list_id/tasks/:id" do
    it "deletes a task" do
      task = create(:task, list: list)

      expect {
        delete list_task_path(list, task)
      }.to change(Task, :count).by(-1)

      expect(response).to redirect_to(list_path(list))
    end

    it "does not delete another user's task" do
      task = create(:task)

      expect {
        delete list_task_path(task.list, task)
      }.not_to change(Task, :count)

      expect(response).to have_http_status(:not_found)
    end
  end
end
