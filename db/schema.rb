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

ActiveRecord::Schema[8.1].define(version: 2026_12_20_220347) do
  create_table "agent_runs", force: :cascade do |t|
    t.integer "ticket_id", null: false
    t.string "agent"
    t.integer "position"
    t.string "status"
    t.json "input"
    t.json "output"
    t.integer "duration_ms"
    t.integer "input_tokens"
    t.integer "output_tokens"
    t.text "error"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["ticket_id"], name: "index_agent_runs_on_ticket_id"
  end

  create_table "tickets", force: :cascade do |t|
    t.string "title"
    t.text "body"
    t.string "customer"
    t.string "status"
    t.string "category"
    t.string "severity"
    t.json "route"
    t.text "draft_response"
    t.text "final_response"
    t.datetime "approved_at"
    t.boolean "edited_by_human"
    t.text "error_message"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
  end

  add_foreign_key "agent_runs", "tickets"
end
