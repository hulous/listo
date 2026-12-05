class CreateTags < ActiveRecord::Migration[8.1]
  def change
    create_table :tags do |t|
      t.references :list, null: false, foreign_key: true
      t.string :name

      t.timestamps
    end

    add_check_constraint(:tags, "char_length(name) BETWEEN 1 AND 30", name: "tags_name_length")

    add_index(:tags, "list_id, lower(name)", unique: true, name: "index_tags_on_list_id_and_lower_name")
  end
end
