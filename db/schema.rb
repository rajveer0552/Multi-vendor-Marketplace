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

ActiveRecord::Schema[7.1].define(version: 2026_12_21_081840) do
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

  create_table "addresses", force: :cascade do |t|
    t.bigint "user_id", null: false
    t.string "full_name", limit: 100, null: false
    t.string "phone", limit: 15, null: false
    t.string "address_line_1", limit: 255, null: false
    t.string "address_line_2", limit: 255
    t.string "city", limit: 100, null: false
    t.string "state", limit: 100, null: false
    t.string "postal_code", limit: 10, null: false
    t.string "country", limit: 2, default: "IN", null: false
    t.boolean "default_shipping", default: false, null: false
    t.boolean "default_billing", default: false, null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["user_id", "created_at"], name: "index_addresses_on_user_id_and_created_at"
    t.index ["user_id"], name: "index_addresses_on_user_id"
    t.index ["user_id"], name: "index_addresses_on_user_id_default_billing", unique: true, where: "(default_billing = true)"
    t.index ["user_id"], name: "index_addresses_on_user_id_default_shipping", unique: true, where: "(default_shipping = true)"
    t.check_constraint "country::text = 'IN'::text", name: "addresses_country_in"
    t.check_constraint "phone::text ~ '^(\\+91)?[6-9][0-9]{9}$'::text", name: "addresses_valid_phone"
    t.check_constraint "postal_code::text ~ '^[0-9]{6}$'::text", name: "addresses_valid_postal_code"
  end

  create_table "cart_items", force: :cascade do |t|
    t.bigint "cart_id", null: false
    t.bigint "product_id", null: false
    t.integer "quantity", default: 1, null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["cart_id", "product_id"], name: "index_cart_items_on_cart_id_and_product_id", unique: true
    t.index ["cart_id"], name: "index_cart_items_on_cart_id"
    t.index ["product_id"], name: "index_cart_items_on_product_id"
    t.check_constraint "quantity > 0 AND quantity <= 999", name: "cart_items_valid_quantity"
  end

  create_table "carts", force: :cascade do |t|
    t.bigint "user_id", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["user_id"], name: "index_carts_on_user_id", unique: true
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

  create_table "inventories", force: :cascade do |t|
    t.bigint "product_id", null: false
    t.integer "quantity", default: 0, null: false
    t.integer "reserved_quantity", default: 0, null: false
    t.integer "low_stock_threshold", default: 10, null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["product_id"], name: "index_inventories_on_product_id", unique: true
    t.check_constraint "low_stock_threshold >= 0", name: "inventories_threshold_non_negative"
    t.check_constraint "quantity >= 0", name: "inventories_quantity_non_negative"
    t.check_constraint "reserved_quantity <= quantity", name: "inventories_reserved_within_quantity"
    t.check_constraint "reserved_quantity >= 0", name: "inventories_reserved_non_negative"
  end

  create_table "inventory_movements", force: :cascade do |t|
    t.bigint "inventory_id", null: false
    t.bigint "performed_by_id", null: false
    t.integer "movement_type", null: false
    t.integer "quantity", null: false
    t.integer "quantity_before", null: false
    t.integer "quantity_after", null: false
    t.string "reason", limit: 500, null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["inventory_id", "created_at"], name: "index_inventory_movements_on_inventory_id_and_created_at"
    t.index ["inventory_id"], name: "index_inventory_movements_on_inventory_id"
    t.index ["performed_by_id"], name: "index_inventory_movements_on_performed_by_id"
    t.check_constraint "movement_type = 0 AND quantity_after = (quantity_before + quantity) OR movement_type = 1 AND quantity_after = (quantity_before - quantity)", name: "inventory_movements_consistent_quantity"
    t.check_constraint "movement_type = ANY (ARRAY[0, 1])", name: "inventory_movements_valid_type"
    t.check_constraint "quantity > 0", name: "inventory_movements_positive_quantity"
    t.check_constraint "quantity_before >= 0 AND quantity_after >= 0", name: "inventory_movements_non_negative_stock"
  end

  create_table "inventory_reservations", force: :cascade do |t|
    t.bigint "inventory_id", null: false
    t.bigint "order_item_id", null: false
    t.integer "quantity", null: false
    t.integer "status", default: 0, null: false
    t.datetime "expires_at", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["expires_at"], name: "index_inventory_reservations_on_expires_at"
    t.index ["inventory_id"], name: "index_inventory_reservations_on_inventory_id"
    t.index ["order_item_id"], name: "index_inventory_reservations_on_order_item_id"
    t.index ["order_item_id"], name: "index_inventory_reservations_on_order_item_id_unique", unique: true
    t.index ["status"], name: "index_inventory_reservations_on_status"
    t.check_constraint "quantity > 0", name: "inventory_reservations_positive_quantity"
    t.check_constraint "status = ANY (ARRAY[0, 1, 2, 3])", name: "inventory_reservations_valid_status"
  end

  create_table "order_items", force: :cascade do |t|
    t.bigint "order_id", null: false
    t.bigint "product_id"
    t.bigint "vendor_profile_id"
    t.string "product_name", limit: 150, null: false
    t.string "sku", limit: 50, null: false
    t.decimal "unit_price", precision: 12, scale: 2, null: false
    t.string "currency", limit: 3, default: "INR", null: false
    t.integer "quantity", null: false
    t.decimal "line_total", precision: 12, scale: 2, null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.bigint "vendor_order_id"
    t.index ["order_id", "product_id"], name: "index_order_items_on_order_id_and_product_id"
    t.index ["order_id"], name: "index_order_items_on_order_id"
    t.index ["product_id"], name: "index_order_items_on_product_id"
    t.index ["vendor_order_id"], name: "index_order_items_on_vendor_order_id"
    t.index ["vendor_profile_id"], name: "index_order_items_on_vendor_profile_id"
    t.index ["vendor_profile_id"], name: "index_order_items_on_vendor_profile_id_coverage"
    t.check_constraint "currency::text = 'INR'::text", name: "order_items_valid_currency"
    t.check_constraint "line_total > 0::numeric", name: "order_items_positive_line_total"
    t.check_constraint "quantity > 0", name: "order_items_positive_quantity"
    t.check_constraint "unit_price > 0::numeric", name: "order_items_positive_unit_price"
  end

  create_table "order_status_histories", force: :cascade do |t|
    t.bigint "order_id", null: false
    t.bigint "actor_id"
    t.string "from_status", limit: 32, null: false
    t.string "to_status", limit: 32, null: false
    t.string "event", limit: 64, null: false
    t.text "note"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["actor_id"], name: "index_order_status_histories_on_actor_id"
    t.index ["order_id", "created_at"], name: "index_order_status_histories_on_order_id_and_created_at"
    t.index ["order_id"], name: "index_order_status_histories_on_order_id"
  end

  create_table "orders", force: :cascade do |t|
    t.bigint "customer_id", null: false
    t.string "order_number", limit: 32, null: false
    t.string "currency", limit: 3, default: "INR", null: false
    t.decimal "subtotal", precision: 12, scale: 2, default: "0.0", null: false
    t.decimal "shipping_amount", precision: 12, scale: 2, default: "0.0", null: false
    t.decimal "tax_amount", precision: 12, scale: 2, default: "0.0", null: false
    t.decimal "discount_amount", precision: 12, scale: 2, default: "0.0", null: false
    t.decimal "total_amount", precision: 12, scale: 2, default: "0.0", null: false
    t.integer "order_status", default: 0, null: false
    t.integer "payment_status", default: 0, null: false
    t.jsonb "shipping_address", default: {}, null: false
    t.jsonb "billing_address", default: {}, null: false
    t.string "idempotency_key", limit: 64
    t.datetime "expires_at"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["customer_id", "created_at"], name: "index_orders_on_customer_id_and_created_at"
    t.index ["customer_id", "order_status"], name: "index_orders_on_customer_id_and_order_status"
    t.index ["customer_id"], name: "index_orders_on_customer_id"
    t.index ["idempotency_key"], name: "index_orders_on_idempotency_key", unique: true, where: "(idempotency_key IS NOT NULL)"
    t.index ["order_number"], name: "index_orders_on_order_number", unique: true
    t.index ["order_status"], name: "index_orders_on_order_status"
    t.index ["payment_status"], name: "index_orders_on_payment_status"
    t.check_constraint "currency::text = 'INR'::text", name: "orders_valid_currency"
    t.check_constraint "order_status = ANY (ARRAY[0, 1, 2, 3, 4, 5, 6, 7])", name: "orders_valid_order_status"
    t.check_constraint "payment_status = ANY (ARRAY[0, 1, 2, 3, 4, 5])", name: "orders_valid_payment_status"
    t.check_constraint "subtotal >= 0::numeric AND shipping_amount >= 0::numeric AND tax_amount >= 0::numeric AND discount_amount >= 0::numeric AND total_amount >= 0::numeric", name: "orders_non_negative_amounts"
  end

  create_table "payment_attempts", force: :cascade do |t|
    t.bigint "payment_id", null: false
    t.string "provider_reference", limit: 100
    t.decimal "amount", precision: 12, scale: 2, null: false
    t.string "currency", limit: 3, default: "INR", null: false
    t.integer "status", default: 0, null: false
    t.string "failure_code", limit: 100
    t.string "failure_message", limit: 500
    t.jsonb "provider_metadata", default: {}
    t.datetime "attempted_at", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["payment_id"], name: "index_payment_attempts_on_payment_id"
    t.index ["status"], name: "index_payment_attempts_on_status"
    t.check_constraint "amount > 0::numeric", name: "payment_attempts_positive_amount"
    t.check_constraint "status = ANY (ARRAY[0, 1, 2, 3, 4])", name: "payment_attempts_valid_status"
  end

  create_table "payments", force: :cascade do |t|
    t.bigint "order_id", null: false
    t.string "provider_reference", limit: 100
    t.decimal "amount", precision: 12, scale: 2, null: false
    t.string "currency", limit: 3, default: "INR", null: false
    t.integer "status", default: 0, null: false
    t.string "provider", limit: 50, default: "stripe", null: false
    t.string "idempotency_key", limit: 64
    t.jsonb "provider_metadata", default: {}
    t.datetime "succeeded_at"
    t.datetime "failed_at"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["idempotency_key"], name: "index_payments_on_idempotency_key", unique: true, where: "(idempotency_key IS NOT NULL)"
    t.index ["order_id"], name: "index_payments_on_order_id", unique: true
    t.index ["provider_reference"], name: "index_payments_on_provider_reference", unique: true, where: "(provider_reference IS NOT NULL)"
    t.index ["status"], name: "index_payments_on_status"
    t.check_constraint "amount > 0::numeric", name: "payments_positive_amount"
    t.check_constraint "currency::text = 'INR'::text", name: "payments_valid_currency"
    t.check_constraint "status = ANY (ARRAY[0, 1, 2, 3, 4])", name: "payments_valid_status"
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
    t.index ["status", "created_at"], name: "index_products_on_status_and_created_at"
    t.index ["status", "name"], name: "index_products_on_status_and_name"
    t.index ["status", "price"], name: "index_products_on_status_and_price"
    t.index ["status"], name: "index_products_on_status"
    t.index ["vendor_profile_id", "sku"], name: "index_products_on_vendor_profile_id_and_sku", unique: true
    t.index ["vendor_profile_id", "status"], name: "index_products_on_vendor_profile_id_and_status"
    t.index ["vendor_profile_id"], name: "index_products_on_vendor_profile_id"
    t.check_constraint "currency::text = 'INR'::text", name: "products_valid_currency"
    t.check_constraint "price > 0::numeric", name: "products_positive_price"
    t.check_constraint "status = ANY (ARRAY[0, 1, 2])", name: "products_valid_status"
  end

  create_table "stripe_events", force: :cascade do |t|
    t.string "stripe_event_id", limit: 100, null: false
    t.string "event_type", limit: 100, null: false
    t.integer "status", default: 0, null: false
    t.jsonb "payload", default: {}
    t.text "error_message"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["event_type"], name: "index_stripe_events_on_event_type"
    t.index ["status"], name: "index_stripe_events_on_status"
    t.index ["stripe_event_id"], name: "index_stripe_events_on_stripe_event_id", unique: true
    t.check_constraint "status = ANY (ARRAY[0, 1, 2, 3])", name: "stripe_events_valid_status"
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

  create_table "vendor_orders", force: :cascade do |t|
    t.bigint "order_id", null: false
    t.bigint "vendor_profile_id", null: false
    t.decimal "subtotal", precision: 12, scale: 2, default: "0.0", null: false
    t.decimal "commission_rate", precision: 5, scale: 4, default: "0.1", null: false
    t.decimal "commission_amount", precision: 12, scale: 2, default: "0.0", null: false
    t.decimal "vendor_earnings", precision: 12, scale: 2, default: "0.0", null: false
    t.string "currency", limit: 3, default: "INR", null: false
    t.integer "fulfilment_status", default: 0, null: false
    t.string "tracking_number", limit: 100
    t.string "carrier", limit: 100
    t.datetime "shipped_at"
    t.datetime "delivered_at"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["fulfilment_status"], name: "index_vendor_orders_on_fulfilment_status"
    t.index ["order_id", "vendor_profile_id"], name: "index_vendor_orders_on_order_and_vendor", unique: true
    t.index ["order_id"], name: "index_vendor_orders_on_order_id"
    t.index ["vendor_profile_id"], name: "index_vendor_orders_on_vendor_profile_id"
    t.check_constraint "currency::text = 'INR'::text", name: "vendor_orders_valid_currency"
    t.check_constraint "fulfilment_status = ANY (ARRAY[0, 1, 2, 3, 4])", name: "vendor_orders_valid_fulfilment_status"
    t.check_constraint "subtotal >= 0::numeric AND commission_amount >= 0::numeric AND vendor_earnings >= 0::numeric", name: "vendor_orders_non_negative_amounts"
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
  add_foreign_key "addresses", "users"
  add_foreign_key "cart_items", "carts"
  add_foreign_key "cart_items", "products"
  add_foreign_key "carts", "users"
  add_foreign_key "inventories", "products"
  add_foreign_key "inventory_movements", "inventories"
  add_foreign_key "inventory_movements", "users", column: "performed_by_id"
  add_foreign_key "inventory_reservations", "inventories"
  add_foreign_key "inventory_reservations", "order_items"
  add_foreign_key "order_items", "orders"
  add_foreign_key "order_items", "products"
  add_foreign_key "order_items", "vendor_orders"
  add_foreign_key "order_items", "vendor_profiles"
  add_foreign_key "order_status_histories", "orders"
  add_foreign_key "order_status_histories", "users", column: "actor_id"
  add_foreign_key "orders", "users", column: "customer_id"
  add_foreign_key "payment_attempts", "payments"
  add_foreign_key "payments", "orders"
  add_foreign_key "products", "categories"
  add_foreign_key "products", "vendor_profiles"
  add_foreign_key "vendor_orders", "orders"
  add_foreign_key "vendor_orders", "vendor_profiles"
  add_foreign_key "vendor_profiles", "users"
  add_foreign_key "vendor_profiles", "users", column: "reviewed_by_id"
end
