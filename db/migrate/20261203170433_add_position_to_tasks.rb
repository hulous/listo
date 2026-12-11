class AddPositionToTasks < ActiveRecord::Migration[8.1]
  def up
    add_column(:tasks, :position, :integer)

    execute <<-SQL
      UPDATE tasks
      SET position = ranked.row_number
      FROM (
        SELECT id, ROW_NUMBER() OVER (PARTITION BY list_id ORDER BY id) AS row_number
        FROM tasks
      ) AS ranked
      WHERE tasks.id = ranked.id
    SQL

    change_column_null(:tasks, :position, false)

    add_index(:tasks, [ :list_id, :position ], unique: true)
    remove_index(:tasks, :list_id)
  end

  def down
    remove_index(:tasks, [ :list_id, :position ])
    add_index(:tasks, :list_id)
    remove_column(:tasks, :position)
  end
end
