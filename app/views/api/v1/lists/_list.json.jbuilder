json.extract! list, :id, :name, :created_at, :updated_at
json.owner do
  json.extract! list.owner, :id, :email
end
json.role list.role_for(current_user)
json.url api_v1_list_url(list)
json.tasks_url api_v1_list_tasks_url(list)
