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

ActiveRecord::Schema[7.1].define(version: 2026_12_02_073822) do
  # These are extensions that must be enabled in order to support this database
  enable_extension "plpgsql"

  create_table "active_storage_attachments", force: :cascade do |t|
    t.string "name", null: false
    t.string "record_type", null: false
    t.bigint "record_id", null: false
    t.bigint "blob_id", null: false
    t.datetime "created_at", null: false
    t.index ["blob_id"], name: "index_active_storage_attachments_on_blob_id"
    t.index ["record_type", "record_id", "name", "blob_id"], name: "index_active_storage_attachments_uniqueness", unique: true
  end

  create_table "active_storage_blobs", force: :cascade do |t|
    t.string "key", null: false
    t.string "filename", null: false
    t.string "content_type"
    t.text "metadata"
    t.string "service_name", null: false
    t.bigint "byte_size", null: false
    t.string "checksum"
    t.datetime "created_at", null: false
    t.index ["key"], name: "index_active_storage_blobs_on_key", unique: true
  end

  create_table "active_storage_variant_records", force: :cascade do |t|
    t.bigint "blob_id", null: false
    t.string "variation_digest", null: false
    t.index ["blob_id", "variation_digest"], name: "index_active_storage_variant_records_uniqueness", unique: true
  end

  create_table "categories", force: :cascade do |t|
    t.string "name", null: false
    t.text "description"
    t.boolean "active", default: true, null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index "lower((name)::text)", name: "index_categories_on_lower_name", unique: true
    t.index ["active"], name: "index_categories_on_active"
  end

  create_table "products", force: :cascade do |t|
    t.bigint "vendor_profile_id", null: false
    t.bigint "category_id", null: false
    t.string "name", null: false
    t.string "sku", null: false
    t.text "description", null: false
    t.decimal "price", precision: 12, scale: 2, null: false
    t.string "currency", default: "INR", null: false
    t.integer "status", default: 0, null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["category_id", "status"], name: "index_products_on_category_id_and_status"
    t.index ["category_id"], name: "index_products_on_category_id"
    t.index ["status"], name: "index_products_on_status"
    t.index ["vendor_profile_id", "sku"], name: "index_products_on_vendor_profile_id_and_sku", unique: true
    t.index ["vendor_profile_id", "status"], name: "index_products_on_vendor_profile_id_and_status"
    t.index ["vendor_profile_id"], name: "index_products_on_vendor_profile_id"
    t.check_constraint "currency::text = 'INR'::text", name: "products_valid_currency"
    t.check_constraint "price > 0::numeric", name: "products_positive_price"
    t.check_constraint "status = ANY (ARRAY[0, 1, 2])", name: "products_valid_status"
  end

  create_table "users", force: :cascade do |t|
    t.string "first_name", null: false
    t.string "last_name", null: false
    t.string "email", default: "", null: false
    t.string "encrypted_password", default: "", null: false
    t.integer "role", default: 0, null: false
    t.string "reset_password_token"
    t.datetime "reset_password_sent_at"
    t.datetime "remember_created_at"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["email"], name: "index_users_on_email", unique: true
    t.index ["reset_password_token"], name: "index_users_on_reset_password_token", unique: true
    t.index ["role"], name: "index_users_on_role"
    t.check_constraint "role = ANY (ARRAY[0, 1, 2])", name: "users_role_check"
  end

  create_table "vendor_profiles", force: :cascade do |t|
    t.bigint "user_id", null: false
    t.string "business_name", null: false
    t.string "store_name", null: false
    t.text "description", null: false
    t.string "business_email", null: false
    t.string "phone_number", null: false
    t.string "address", null: false
    t.string "city", null: false
    t.string "state", null: false
    t.string "country", null: false
    t.string "postal_code", null: false
    t.integer "status", default: 0, null: false
    t.text "rejection_reason"
    t.datetime "reviewed_at"
    t.bigint "reviewed_by_id"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index "lower((store_name)::text)", name: "index_vendor_profiles_on_lower_store_name", unique: true
    t.index ["reviewed_by_id"], name: "index_vendor_profiles_on_reviewed_by_id"
    t.index ["status"], name: "index_vendor_profiles_on_status"
    t.index ["user_id"], name: "index_vendor_profiles_on_user_id", unique: true
    t.check_constraint "status = ANY (ARRAY[0, 1, 2])", name: "vendor_profiles_status_check"
  end

  add_foreign_key "active_storage_attachments", "active_storage_blobs", column: "blob_id"
  add_foreign_key "active_storage_variant_records", "active_storage_blobs", column: "blob_id"
  add_foreign_key "products", "categories"
  add_foreign_key "products", "vendor_profiles"
  add_foreign_key "vendor_profiles", "users"
  add_foreign_key "vendor_profiles", "users", column: "reviewed_by_id"
end
