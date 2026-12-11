class AddSearchableToTasks < ActiveRecord::Migration[8.1]
  def change
    add_column(
      :tasks,
      :searchable,
      :virtual,
      type: :tsvector,
      as: "to_tsvector('simple', coalesce(title, '') || ' ' || coalesce(notes, ''))",
      stored: true
    )

    add_index(:tasks, :searchable, using: :gin)
  end
end
