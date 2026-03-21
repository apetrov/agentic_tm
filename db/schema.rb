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

ActiveRecord::Schema[8.1].define(version: 2026_03_21_123500) do
  create_table "comments", force: :cascade do |t|
    t.string "author", null: false
    t.text "body", null: false
    t.datetime "created_at", null: false
    t.integer "task_id", null: false
    t.datetime "updated_at", null: false
    t.index ["task_id"], name: "index_comments_on_task_id"
  end

  create_table "epics", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.text "description"
    t.integer "project_id", null: false
    t.string "status", default: "planned", null: false
    t.string "title", null: false
    t.datetime "updated_at", null: false
    t.index ["project_id"], name: "index_epics_on_project_id"
  end

  create_table "projects", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.text "description"
    t.string "git_repo"
    t.string "name", null: false
    t.datetime "updated_at", null: false
    t.index ["git_repo"], name: "index_projects_on_git_repo", unique: true
  end

  create_table "tasks", force: :cascade do |t|
    t.string "assignee"
    t.string "branch_name"
    t.string "commit_sha"
    t.datetime "created_at", null: false
    t.text "description"
    t.date "due_on"
    t.integer "epic_id", null: false
    t.text "labels", default: "[]", null: false
    t.integer "lock_version", default: 0, null: false
    t.string "pr_url"
    t.string "priority"
    t.string "status", default: "todo", null: false
    t.string "title", null: false
    t.datetime "updated_at", null: false
    t.index ["epic_id"], name: "index_tasks_on_epic_id"
  end

  add_foreign_key "comments", "tasks"
  add_foreign_key "epics", "projects"
  add_foreign_key "tasks", "epics"
end
