class AddReminderQueryIndexes < ActiveRecord::Migration[8.1]
  def change
    add_index :tasks, [ :due_on, :list_id ],
      name: "index_tasks_on_due_on_and_list_id_incomplete",
      where: "completed = false"

    add_index :list_memberships, [ :user_id, :role ],
      name: "index_list_memberships_on_user_id_and_role"
  end
end
