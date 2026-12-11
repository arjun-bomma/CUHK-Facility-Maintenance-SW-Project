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

ActiveRecord::Schema[8.1].define(version: 2026_12_11_000001) do
  create_table "facilities", force: :cascade do |t|
    t.string "name", null: false
    t.string "code", null: false
    t.string "description"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["code"], name: "index_facilities_on_code", unique: true
  end

  create_table "maintenance_requests", force: :cascade do |t|
    t.string "title", null: false
    t.text "description", null: false
    t.string "priority", default: "medium", null: false
    t.string "status", default: "reported", null: false
    t.integer "facility_id", null: false
    t.integer "reporter_id", null: false
    t.integer "assignee_id"
    t.text "resolution_note"
    t.datetime "resolved_at"
    t.integer "resolved_by_id"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.integer "lock_version", default: 0, null: false
    t.index ["assignee_id"], name: "index_maintenance_requests_on_assignee_id"
    t.index ["facility_id"], name: "index_maintenance_requests_on_facility_id"
    t.index ["priority"], name: "index_maintenance_requests_on_priority"
    t.index ["reporter_id"], name: "index_maintenance_requests_on_reporter_id"
    t.index ["resolved_by_id"], name: "index_maintenance_requests_on_resolved_by_id"
    t.index ["status"], name: "index_maintenance_requests_on_status"
  end

  create_table "status_changes", force: :cascade do |t|
    t.integer "maintenance_request_id", null: false
    t.integer "actor_id", null: false
    t.string "from_status", null: false
    t.string "to_status", null: false
    t.text "note"
    t.datetime "created_at", null: false
    t.index ["actor_id"], name: "index_status_changes_on_actor_id"
    t.index ["maintenance_request_id"], name: "index_status_changes_on_maintenance_request_id"
  end

  create_table "users", force: :cascade do |t|
    t.string "name", null: false
    t.string "email", null: false
    t.string "password_digest", null: false
    t.string "role", default: "reporter", null: false
    t.integer "facility_id"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["email"], name: "index_users_on_email", unique: true
    t.index ["facility_id"], name: "index_users_on_facility_id"
    t.index ["role"], name: "index_users_on_role"
  end

  add_foreign_key "maintenance_requests", "facilities"
  add_foreign_key "maintenance_requests", "users", column: "assignee_id"
  add_foreign_key "maintenance_requests", "users", column: "reporter_id"
  add_foreign_key "maintenance_requests", "users", column: "resolved_by_id"
  add_foreign_key "status_changes", "maintenance_requests"
  add_foreign_key "status_changes", "users", column: "actor_id"
  add_foreign_key "users", "facilities"
end
