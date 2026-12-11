json.extract! task, :id, :list_id, :title, :notes, :due_on, :priority, :completed, :completed_at, :position, :created_at, :updated_at
json.tags task.tags.map(&:name)
json.url api_v1_list_task_url(task.list_id, task)
