class AddCascadeDeletesToTags < ActiveRecord::Migration[8.1]
  def change
    remove_foreign_key :tags, :lists
    add_foreign_key :tags, :lists, on_delete: :cascade

    remove_foreign_key :taggings, :tags
    add_foreign_key :taggings, :tags, on_delete: :cascade

    remove_foreign_key :taggings, :tasks
    add_foreign_key :taggings, :tasks, on_delete: :cascade
  end
end
