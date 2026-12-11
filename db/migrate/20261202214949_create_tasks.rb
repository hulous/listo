class CreateTasks < ActiveRecord::Migration[8.1]
  def change
    create_table :tasks do |t|
      t.references :list, null: false, foreign_key: { on_delete: :cascade }
      t.string :title, null: false
      t.text :notes
      t.date :due_on
      t.integer :priority, null: false, default: 1
      t.boolean :completed, null: false, default: false
      t.datetime :completed_at

      t.timestamps
    end

    add_check_constraint :tasks, "char_length(btrim(title)) BETWEEN 1 AND 200", name: "tasks_title_length"
    add_check_constraint :tasks, "priority IN (0, 1, 2)", name: "tasks_priority_range"
    add_check_constraint :tasks, "completed = (completed_at IS NOT NULL)", name: "tasks_completed_consistency"

    add_index :tasks, :due_on, where: "completed = false", name: "index_tasks_on_due_on_incomplete"
  end
end
