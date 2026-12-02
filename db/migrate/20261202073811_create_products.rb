# frozen_string_literal: true

class CreateProducts < ActiveRecord::Migration[7.1]
  def change
    create_table :products do |t|
      t.references :vendor_profile, null: false, foreign_key: true
      t.references :category, null: false, foreign_key: true

      t.string :name, null: false
      t.string :sku, null: false
      t.text :description, null: false

      t.decimal :price, precision: 12, scale: 2, null: false
      t.string :currency, null: false, default: "INR"

      t.integer :status, null: false, default: 0

      t.timestamps
    end

    add_index :products,
              %i[vendor_profile_id sku],
              unique: true

    add_index :products, %i[vendor_profile_id status]
    add_index :products, %i[category_id status]
    add_index :products, :status

    add_check_constraint :products,
                         "price > 0",
                         name: "products_positive_price"

    add_check_constraint :products,
                         "status IN (0, 1, 2)",
                         name: "products_valid_status"

    add_check_constraint :products,
                         "currency = 'INR'",
                         name: "products_valid_currency"
  end
end