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

ActiveRecord::Schema[8.1].define(version: 2026_03_26_164431) do
  # These are extensions that must be enabled in order to support this database
  enable_extension "pg_catalog.plpgsql"

  create_table "ping_results", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.text "error_message"
    t.integer "http_status_code"
    t.float "response_time_ms"
    t.bigint "server_monitor_id"
    t.boolean "status"
    t.string "target_url"
    t.datetime "updated_at", null: false
    t.bigint "user_id"
    t.index ["server_monitor_id"], name: "index_ping_results_on_server_monitor_id"
    t.index ["user_id"], name: "index_ping_results_on_user_id"
  end

  create_table "server_monitors", force: :cascade do |t|
    t.boolean "active", default: true, null: false
    t.datetime "created_at", null: false
    t.integer "interval_seconds", default: 300, null: false
    t.string "target_url", null: false
    t.datetime "updated_at", null: false
    t.bigint "user_id", null: false
    t.index ["user_id", "target_url"], name: "index_server_monitors_on_user_id_and_target_url", unique: true
    t.index ["user_id"], name: "index_server_monitors_on_user_id"
  end

  create_table "sessions", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.string "ip_address"
    t.datetime "updated_at", null: false
    t.string "user_agent"
    t.bigint "user_id", null: false
    t.index ["user_id"], name: "index_sessions_on_user_id"
  end

  create_table "users", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.string "email_address", null: false
    t.string "password_digest", null: false
    t.datetime "updated_at", null: false
    t.index ["email_address"], name: "index_users_on_email_address", unique: true
  end

  add_foreign_key "ping_results", "server_monitors"
  add_foreign_key "ping_results", "users"
  add_foreign_key "server_monitors", "users"
  add_foreign_key "sessions", "users"
end
