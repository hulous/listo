json.data @lists, partial: "api/v1/lists/list", as: :list
json.partial! "api/v1/shared/meta", pagination: @pagination
