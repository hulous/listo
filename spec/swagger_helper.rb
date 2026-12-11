require "rails_helper"

RSpec.configure do |config|
  config.openapi_root = Rails.root.join("swagger").to_s
  config.openapi_specs = {
    "v1/swagger.yaml" => {
      openapi: "3.0.1",
      info: {
        title: "Listo API",
        version: "v1",
        description: "Manage lists and tasks with a Listo personal access token."
      },
      servers: [ { url: "{protocol}://{host}", variables: {
        protocol: { default: "http", enum: %w[http https] },
        host: { default: "localhost:3000" }
      } } ],
      components: {
        securitySchemes: {
          bearerAuth: { type: :http, scheme: :bearer, bearerFormat: "Listo API token" }
        },
        schemas: {
          Error: {
            type: :object,
            required: [ "error" ],
            properties: { error: { type: :string }, detail: { type: :string } }
          },
          List: {
            type: :object,
            required: %w[id name],
            properties: {
              id: { type: :integer }, name: { type: :string },
              owner: { type: :object }, created_at: { type: :string, format: :date_time },
              updated_at: { type: :string, format: :date_time },
              role: { type: :string }, url: { type: :string, format: :uri },
              tasks_url: { type: :string, format: :uri }
            }
          },
          Task: {
            type: :object,
            required: %w[id title completed],
            properties: {
              id: { type: :integer }, list_id: { type: :integer }, title: { type: :string }, notes: { type: :string, nullable: true },
              due_on: { type: :string, format: :date, nullable: true },
              priority: { type: :string }, completed: { type: :boolean }, position: { type: :integer },
              completed_at: { type: :string, format: :date_time, nullable: true },
              created_at: { type: :string, format: :date_time },
              updated_at: { type: :string, format: :date_time },
              tags: { type: :array, items: { type: :string } },
              url: { type: :string, format: :uri }
            }
          },
          PaginatedLists: {
            type: :object,
            properties: {
              data: { type: :array, items: { "$ref": "#/components/schemas/List" } },
              meta: { "$ref": "#/components/schemas/Pagination" }
            }
          },
          PaginatedTasks: {
            type: :object,
            properties: {
              data: { type: :array, items: { "$ref": "#/components/schemas/Task" } },
              meta: { "$ref": "#/components/schemas/Pagination" }
            }
          },
          Pagination: {
            type: :object,
            properties: {
              page: { type: :integer }, per_page: { type: :integer },
              total_count: { type: :integer }, total_pages: { type: :integer }
            }
          }
        }
      },
      security: [ { bearerAuth: [] } ],
      paths: {}
    }
  }
  config.openapi_format = :yaml
  config.openapi_strict_schema_validation = true
end
