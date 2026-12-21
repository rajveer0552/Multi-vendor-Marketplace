# frozen_string_literal: true

class CreateAddresses < ActiveRecord::Migration[7.1]
  def change
    create_table :addresses do |t|
      t.references :user, null: false, foreign_key: true, index: true

      t.string :full_name,      null: false, limit: 100
      t.string :phone,          null: false, limit: 15
      t.string :address_line_1, null: false, limit: 255
      t.string :address_line_2, limit: 255
      t.string :city,           null: false, limit: 100
      t.string :state,          null: false, limit: 100
      t.string :postal_code,    null: false, limit: 10
      t.string :country,        null: false, default: "IN", limit: 2

      t.boolean :default_shipping, null: false, default: false
      t.boolean :default_billing,  null: false, default: false

      t.timestamps
    end

    # Partial unique index: at most one default_shipping per user
    add_index :addresses,
              :user_id,
              unique: true,
              where: "default_shipping = true",
              name: "index_addresses_on_user_id_default_shipping"

    # Partial unique index: at most one default_billing per user
    add_index :addresses,
              :user_id,
              unique: true,
              where: "default_billing = true",
              name: "index_addresses_on_user_id_default_billing"

    # Query index for listing all addresses by user
    add_index :addresses, %i[user_id created_at],
              name: "index_addresses_on_user_id_and_created_at"

    # Check constraint: country must be IN initially
    add_check_constraint :addresses,
                         "country = 'IN'",
                         name: "addresses_country_in"

    # Check constraint: postal code must be exactly 6 digits (Indian PIN)
    add_check_constraint :addresses,
                         "postal_code ~ '^[0-9]{6}$'",
                         name: "addresses_valid_postal_code"

    # Check constraint: phone must be 10 digits (optionally prefixed with +91)
    add_check_constraint :addresses,
                         "phone ~ '^(\\+91)?[6-9][0-9]{9}$'",
                         name: "addresses_valid_phone"
  end
end
