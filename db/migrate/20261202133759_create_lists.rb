class CreateLists < ActiveRecord::Migration[8.1]
  def change
    create_table :lists do |t|
      t.references :owner, null: false, foreign_key: { to_table: :users, on_delete: :cascade }
      t.string :name, null: false

      t.timestamps
    end

    # Database rufuses blank or overly long names
    add_check_constraint :lists, "char_length(btrim(name)) BETWEEN 1 AND 100", name: "lists_name_length"

    # User can not have two lists with the same name
    add_index :lists, [ :owner_id, :name ], unique: true
  end
end
