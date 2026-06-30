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

ActiveRecord::Schema[7.2].define(version: 2026_07_01_000003) do
  # These are extensions that must be enabled in order to support this database
  enable_extension "pgcrypto"
  enable_extension "plpgsql"

  create_table "work_item_comments", force: :cascade do |t|
    t.uuid "work_item_id", null: false
    t.string "actor_service", null: false
    t.text "body", null: false
    t.jsonb "metadata", default: {}, null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["work_item_id", "created_at"], name: "index_work_item_comments_on_work_item_id_and_created_at"
  end

  create_table "work_item_events", force: :cascade do |t|
    t.uuid "work_item_id", null: false
    t.string "actor_service", null: false
    t.string "event_type", null: false
    t.jsonb "payload", default: {}, null: false
    t.datetime "created_at", null: false
    t.index ["event_type"], name: "index_work_item_events_on_event_type"
    t.index ["work_item_id", "created_at"], name: "index_work_item_events_on_work_item_id_and_created_at"
  end

  create_table "work_items", id: :uuid, default: -> { "gen_random_uuid()" }, force: :cascade do |t|
    t.string "title", null: false
    t.text "description", null: false
    t.string "requester_service", null: false
    t.string "owner_service", null: false
    t.string "status", default: "pending", null: false
    t.integer "priority", default: 3, null: false
    t.string "item_type", default: "requirement", null: false
    t.uuid "parent_id"
    t.jsonb "payload", default: {}, null: false
    t.jsonb "resolution", default: {}, null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["owner_service", "status", "priority", "created_at"], name: "idx_on_owner_service_status_priority_created_at_6b99720fb5"
    t.index ["parent_id"], name: "index_work_items_on_parent_id"
    t.index ["payload"], name: "index_work_items_on_payload", using: :gin
    t.index ["requester_service"], name: "index_work_items_on_requester_service"
  end

  add_foreign_key "work_item_comments", "work_items"
  add_foreign_key "work_item_events", "work_items"
  add_foreign_key "work_items", "work_items", column: "parent_id"
end
