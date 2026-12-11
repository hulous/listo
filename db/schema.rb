# This file is auto-generated from the current state of the database. Instead
# of editing this file, please use the migrations feature of Active Record to
# incrementally modify your database, and then regenerate this schema definition.
#
# This file is the source Rails uses to define your schema when running `bin/rails
# db:schema:load`. When creating a new database, `bin/rails db:schema:load` tends to
# be faster and is potentially less error prone than running all of your
# migrations from scratch. Old migrations may fail to apply correctly if those
# migrations use external dependencies or application code.
#
# It's strongly recommended that you check this file into your version control system.

ActiveRecord::Schema[8.1].define(version: 2026_12_08_225000) do
  # These are extensions that must be enabled in order to support this database
  enable_extension "pg_catalog.plpgsql"

  create_table "api_tokens", force: :cascade do |t|
    t.bigint "user_id", null: false
    t.string "name", null: false
    t.string "token_digest", null: false
    t.datetime "last_used_at"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["token_digest"], name: "index_api_tokens_on_token_digest", unique: true
    t.index ["user_id"], name: "index_api_tokens_on_user_id"
    t.check_constraint "char_length(name::text) >= 1 AND char_length(name::text) <= 50", name: "api_tokens_name_length"
  end

  create_table "list_memberships", force: :cascade do |t|
    t.bigint "list_id", null: false
    t.bigint "user_id", null: false
    t.integer "role", default: 0, null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["list_id", "user_id"], name: "index_list_memberships_on_list_id_and_user_id", unique: true
    t.index ["user_id", "role"], name: "index_list_memberships_on_user_id_and_role"
    t.index ["user_id"], name: "index_list_memberships_on_user_id"
    t.check_constraint "role = ANY (ARRAY[0, 1])", name: "list_memberships_role_change"
  end

  create_table "lists", force: :cascade do |t|
    t.bigint "owner_id", null: false
    t.string "name", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["owner_id", "name"], name: "index_lists_on_owner_id_and_name", unique: true
    t.index ["owner_id"], name: "index_lists_on_owner_id"
    t.check_constraint "char_length(btrim(name::text)) >= 1 AND char_length(btrim(name::text)) <= 100", name: "lists_name_length"
  end

  create_table "taggings", force: :cascade do |t|
    t.bigint "task_id", null: false
    t.bigint "tag_id", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["tag_id"], name: "index_taggings_on_tag_id"
    t.index ["task_id", "tag_id"], name: "index_taggings_on_task_id_and_tag_id", unique: true
    t.index ["task_id"], name: "index_taggings_on_task_id"
  end

  create_table "tags", force: :cascade do |t|
    t.bigint "list_id", null: false
    t.string "name"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index "list_id, lower((name)::text)", name: "index_tags_on_list_id_and_lower_name", unique: true
    t.index ["list_id"], name: "index_tags_on_list_id"
    t.check_constraint "char_length(name::text) >= 1 AND char_length(name::text) <= 30", name: "tags_name_length"
  end

  create_table "tasks", force: :cascade do |t|
    t.bigint "list_id", null: false
    t.string "title", null: false
    t.text "notes"
    t.date "due_on"
    t.integer "priority", default: 1, null: false
    t.boolean "completed", default: false, null: false
    t.datetime "completed_at"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.integer "position", null: false
    t.virtual "searchable", type: :tsvector, as: "to_tsvector('simple'::regconfig, (((COALESCE(title, ''::character varying))::text || ' '::text) || COALESCE(notes, ''::text)))", stored: true
    t.index ["due_on", "list_id"], name: "index_tasks_on_due_on_and_list_id_incomplete", where: "(completed = false)"
    t.index ["due_on"], name: "index_tasks_on_due_on_incomplete", where: "(completed = false)"
    t.index ["list_id", "position"], name: "index_tasks_on_list_id_and_position", unique: true
    t.index ["searchable"], name: "index_tasks_on_searchable", using: :gin
    t.check_constraint "char_length(btrim(title::text)) >= 1 AND char_length(btrim(title::text)) <= 200", name: "tasks_title_length"
    t.check_constraint "completed = (completed_at IS NOT NULL)", name: "tasks_completed_consistency"
    t.check_constraint "priority = ANY (ARRAY[0, 1, 2])", name: "tasks_priority_range"
  end

  create_table "users", force: :cascade do |t|
    t.string "email", default: "", null: false
    t.string "encrypted_password", default: "", null: false
    t.string "reset_password_token"
    t.datetime "reset_password_sent_at"
    t.datetime "remember_created_at"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.boolean "reminders_enabled", default: true, null: false
    t.date "last_reminder_on"
    t.string "locale", default: "en", null: false
    t.index ["email"], name: "index_users_on_email", unique: true
    t.index ["reset_password_token"], name: "index_users_on_reset_password_token", unique: true
  end

  add_foreign_key "api_tokens", "users", on_delete: :cascade
  add_foreign_key "list_memberships", "lists", on_delete: :cascade
  add_foreign_key "list_memberships", "users", on_delete: :cascade
  add_foreign_key "lists", "users", column: "owner_id", on_delete: :cascade
  add_foreign_key "taggings", "tags", on_delete: :cascade
  add_foreign_key "taggings", "tasks", on_delete: :cascade
  add_foreign_key "tags", "lists", on_delete: :cascade
  add_foreign_key "tasks", "lists", on_delete: :cascade
end
