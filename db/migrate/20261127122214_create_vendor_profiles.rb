# frozen_string_literal: true

class CreateVendorProfiles < ActiveRecord::Migration[7.1]
  def change
    create_table :vendor_profiles do |t|
      t.references :user, null: false, foreign_key: true, index: { unique: true }

      t.string :business_name, null: false
      t.string :store_name, null: false
      t.text :description, null: false
      t.string :business_email, null: false
      t.string :phone_number, null: false
      t.string :address, null: false
      t.string :city, null: false
      t.string :state, null: false
      t.string :country, null: false
      t.string :postal_code, null: false

      t.integer :status, null: false, default: 0

      t.text :rejection_reason
      t.datetime :reviewed_at

      t.references :reviewed_by,
                   foreign_key: { to_table: :users }

      t.timestamps null: false
    end

    add_index :vendor_profiles, :status

    add_index :vendor_profiles,
              "LOWER(store_name)",
              unique: true,
              name: "index_vendor_profiles_on_lower_store_name"

    add_check_constraint :vendor_profiles,
                         "status IN (0, 1, 2)",
                         name: "vendor_profiles_status_check"
  end
end