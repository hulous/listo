require "swagger_helper"

RSpec.describe "Listo API v1", type: :request do
  path "/api/v1/lists" do
    get "List accessible lists" do
      tags "Lists"
      produces "application/json"
      parameter name: :page, in: :query, type: :integer, required: false
      response(200, "lists returned") do
        schema "$ref" => "#/components/schemas/PaginatedLists"
        let(:user) { create(:user) }
        let(:Authorization) { "Bearer #{create(:api_token, user: user).raw_token}" }
        let(:page) { 1 }
        run_test!
      end
    end

    post "Create a list" do
      tags "Lists"
      consumes "application/json"
      produces "application/json"
      parameter name: :list, in: :body, required: true, schema: {
        type: :object, required: [ "list" ], properties: {
          list: { type: :object, required: [ "name" ], properties: { name: { type: :string } } }
        }
      }
      response(201, "list created") do
        schema type: :object, properties: {
          data: { "$ref": "#/components/schemas/List" }
        }
        let(:user) { create(:user) }
        let(:Authorization) { "Bearer #{create(:api_token, user: user).raw_token}" }
        let(:list) { { list: { name: "Errands" } } }
        run_test!
      end
    end
  end

  path "/api/v1/lists/{id}" do
    parameter name: :id, in: :path, type: :integer

    get "Show a list" do
      tags "Lists"
      produces "application/json"
      response(200, "list returned") do
        schema type: :object, properties: { data: { "$ref": "#/components/schemas/List" } }
        let(:user) { create(:user) }
        let(:list_record) { create(:list, owner: user) }
        let(:id) { list_record.id }
        let(:Authorization) { "Bearer #{create(:api_token, user: user).raw_token}" }
        run_test!
      end
    end

    patch "Update a list" do
      tags "Lists"
      consumes "application/json"
      parameter name: :list, in: :body, required: true, schema: {
        type: :object, required: [ "list" ], properties: {
          list: { type: :object, properties: { name: { type: :string } } }
        }
      }
      response(200, "list updated") do
        schema type: :object, properties: { data: { "$ref": "#/components/schemas/List" } }
        let(:user) { create(:user) }
        let(:list_record) { create(:list, owner: user) }
        let(:id) { list_record.id }
        let(:Authorization) { "Bearer #{create(:api_token, user: user).raw_token}" }
        let(:list) { { list: { name: "Updated" } } }
        run_test!
      end
    end

    delete "Delete a list" do
      tags "Lists"
      response(204, "list deleted") do
        let(:user) { create(:user) }
        let(:list_record) { create(:list, owner: user) }
        let(:id) { list_record.id }
        let(:Authorization) { "Bearer #{create(:api_token, user: user).raw_token}" }
        run_test!
      end
    end

    path "/api/v1/lists/{list_id}/tasks" do
      parameter name: :list_id, in: :path, type: :integer

      get "List tasks" do
        tags "Tasks"
        produces "application/json"
        parameter name: :page, in: :query, type: :integer, required: false
        parameter name: :"filter[status]", in: :query, type: :string, required: false, enum: %w[open completed]
        parameter name: :"filter[q]", in: :query, type: :string, required: false
        response(200, "tasks returned") do
          schema "$ref" => "#/components/schemas/PaginatedTasks"
          let(:user) { create(:user) }
          let(:list_id) { create(:list, owner: user).id }
          let(:Authorization) { "Bearer #{create(:api_token, user: user).raw_token}" }
          let(:page) { 1 }
          run_test!
        end
      end

      post "Create a task" do
        tags "Tasks"
        consumes "application/json"
        produces "application/json"
        parameter name: :task, in: :body, required: true, schema: {
          type: :object, required: [ "task" ], properties: {
            task: { type: :object, required: [ "title" ], properties: {
              title: { type: :string }, notes: { type: :string }, due_on: { type: :string, format: :date },
              priority: { type: :string }, completed: { type: :boolean }, tag_list: { type: :string }
            } }
          }
        }
        response(201, "task created") do
          schema type: :object, properties: { data: { "$ref": "#/components/schemas/Task" } }
          let(:user) { create(:user) }
          let(:list_id) { create(:list, owner: user).id }
          let(:Authorization) { "Bearer #{create(:api_token, user: user).raw_token}" }
          let(:task) { { task: { title: "Buy groceries" } } }
          run_test!
        end
      end
    end

    path "/api/v1/lists/{list_id}/tasks/{id}" do
      parameter name: :list_id, in: :path, type: :integer
      parameter name: :id, in: :path, type: :integer

      get "Show a task" do
        tags "Tasks"
        produces "application/json"
        response(200, "task returned") do
          schema type: :object, properties: { data: { "$ref": "#/components/schemas/Task" } }
          let(:user) { create(:user) }
          let(:list_record) { create(:list, owner: user) }
          let(:task_record) { create(:task, list: list_record) }
          let(:list_id) { list_record.id }
          let(:id) { task_record.id }
          let(:Authorization) { "Bearer #{create(:api_token, user: user).raw_token}" }
          run_test!
        end
      end

      patch "Update a task" do
        tags "Tasks"
        consumes "application/json"
        parameter name: :task, in: :body, required: true, schema: {
          type: :object, required: [ "task" ], properties: {
            task: { type: :object, properties: { title: { type: :string }, completed: { type: :boolean } } }
          }
        }
        response(200, "task updated") do
          schema type: :object, properties: { data: { "$ref": "#/components/schemas/Task" } }
          let(:user) { create(:user) }
          let(:list_record) { create(:list, owner: user) }
          let(:task_record) { create(:task, list: list_record) }
          let(:list_id) { list_record.id }
          let(:id) { task_record.id }
          let(:Authorization) { "Bearer #{create(:api_token, user: user).raw_token}" }
          let(:task) { { task: { title: "Updated" } } }
          run_test!
        end
      end

      delete "Delete a task" do
        tags "Tasks"
        response(204, "task deleted") do
          let(:user) { create(:user) }
          let(:list_record) { create(:list, owner: user) }
          let(:task_record) { create(:task, list: list_record) }
          let(:list_id) { list_record.id }
          let(:id) { task_record.id }
          let(:Authorization) { "Bearer #{create(:api_token, user: user).raw_token}" }
          run_test!
        end
      end
    end
  end
end
