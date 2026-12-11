class CreateListMemberships < ActiveRecord::Migration[8.1]
  def change
    create_table :list_memberships do |t|
      t.references :list, null: false, foreign_key: { on_delete: :cascade }, index: false
      t.references :user, null: false, foreign_key: { on_delete: :cascade }
      t.integer :role, null: false, default: 0

      t.timestamps
    end

    add_index :list_memberships, [ :list_id, :user_id ], unique: true
    add_check_constraint :list_memberships, "role IN (0, 1)", name: "list_memberships_role_change"
  end
end
