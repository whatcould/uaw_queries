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

ActiveRecord::Schema[8.1].define(version: 2026_12_25_211347) do
  # These are extensions that must be enabled in order to support this database
  enable_extension "pg_catalog.plpgsql"

  create_table "databases", force: :cascade do |t|
    t.string "name"
    t.string "airbyte_source_id"
    t.string "host"
    t.string "port"
    t.string "database_name"
    t.string "user"
    t.string "password"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.json "table_names", default: [], null: false
    t.json "view_names", default: [], null: false
    t.json "schema_names", default: [], null: false
    t.string "airbyte_connection_id"
    t.integer "sync_seconds"
    t.integer "rows_synced"
    t.integer "recent_sync_seconds"
  end

  create_table "db_sources", force: :cascade do |t|
    t.string "name"
    t.string "type"
    t.bigint "database_id", null: false
    t.text "source"
    t.json "view_references", default: [], null: false
    t.json "table_references", default: [], null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.string "db_schema", default: "public", null: false
    t.index ["database_id"], name: "index_db_sources_on_database_id"
  end

  create_table "db_tables", force: :cascade do |t|
    t.string "name"
    t.bigint "database_id", null: false
    t.string "db_schema"
    t.json "columns", default: [], null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.bigint "row_count", default: 0, null: false
    t.index ["database_id"], name: "index_db_tables_on_database_id"
  end

  create_table "query_runs", force: :cascade do |t|
    t.bigint "stream_id", null: false
    t.float "runtime"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.text "exception"
    t.index ["stream_id"], name: "index_query_runs_on_stream_id"
  end

  create_table "streams", force: :cascade do |t|
    t.string "name"
    t.string "namespace"
    t.integer "field_count"
    t.text "view_sql"
    t.bigint "database_id", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.integer "kind", default: 0, null: false
    t.float "average_runtime"
    t.integer "views_referenced_count"
    t.integer "nested_view_depth"
    t.integer "total_nested_views_referenced"
    t.float "last_runtime"
    t.boolean "active", default: false
    t.index ["database_id"], name: "index_streams_on_database_id"
  end

  create_table "versions", force: :cascade do |t|
    t.string "whodunnit"
    t.datetime "created_at"
    t.bigint "item_id", null: false
    t.string "item_type", null: false
    t.string "event", null: false
    t.text "object"
    t.index ["item_type", "item_id"], name: "index_versions_on_item_type_and_item_id"
  end

  add_foreign_key "db_sources", "databases"
  add_foreign_key "db_tables", "databases"
  add_foreign_key "query_runs", "streams"
  add_foreign_key "streams", "databases"
end
