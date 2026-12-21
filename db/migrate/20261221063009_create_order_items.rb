# frozen_string_literal: true

class CreateOrderItems < ActiveRecord::Migration[7.1]
  def change
    create_table :order_items do |t|
      t.references :order,
                   null: false,
                   foreign_key: true,
                   index: true

      # Nullable — set to NULL if product is later deleted; snapshot preserves history
      t.references :product,
                   null: true,
                   foreign_key: true,
                   index: true

      # Nullable — set to NULL if vendor profile is later deleted
      t.references :vendor_profile,
                   null: true,
                   foreign_key: true,
                   index: true

      # Immutable snapshots at the moment the order was placed
      t.string  :product_name, null: false, limit: 150
      t.string  :sku,          null: false, limit: 50
      t.decimal :unit_price,   null: false, precision: 12, scale: 2
      t.string  :currency,     null: false, default: "INR", limit: 3

      t.integer :quantity, null: false
      t.decimal :line_total, null: false, precision: 12, scale: 2

      t.timestamps
    end

    add_index :order_items, %i[order_id product_id],
              name: "index_order_items_on_order_id_and_product_id"

    add_index :order_items, %i[vendor_profile_id],
              name: "index_order_items_on_vendor_profile_id_coverage"

    # Check constraints
    add_check_constraint :order_items,
                         "quantity > 0",
                         name: "order_items_positive_quantity"

    add_check_constraint :order_items,
                         "unit_price > 0",
                         name: "order_items_positive_unit_price"

    add_check_constraint :order_items,
                         "line_total > 0",
                         name: "order_items_positive_line_total"

    add_check_constraint :order_items,
                         "currency = 'INR'",
                         name: "order_items_valid_currency"
  end
end
