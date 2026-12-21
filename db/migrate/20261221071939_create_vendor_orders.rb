# frozen_string_literal: true

class CreateVendorOrders < ActiveRecord::Migration[7.1]
  def change
    create_table :vendor_orders do |t|
      t.references :order,          null: false, foreign_key: true, index: true
      t.references :vendor_profile, null: false, foreign_key: true, index: true

      # Monetary totals for this vendor's portion
      t.decimal :subtotal,       precision: 12, scale: 2, null: false, default: "0.00"
      t.decimal :commission_rate, precision: 5,  scale: 4, null: false, default: "0.1000"
      t.decimal :commission_amount, precision: 12, scale: 2, null: false, default: "0.00"
      t.decimal :vendor_earnings,   precision: 12, scale: 2, null: false, default: "0.00"
      t.string  :currency,       null: false, default: "INR", limit: 3

      # Fulfilment status for this vendor's suborder
      # 0=pending 1=processing 2=shipped 3=delivered 4=cancelled
      t.integer :fulfilment_status, null: false, default: 0

      t.string :tracking_number, limit: 100
      t.string :carrier,         limit: 100
      t.datetime :shipped_at
      t.datetime :delivered_at

      t.timestamps
    end

    # One vendor_order per vendor per parent order
    add_index :vendor_orders, %i[order_id vendor_profile_id],
              unique: true,
              name: "index_vendor_orders_on_order_and_vendor"

    add_index :vendor_orders, :fulfilment_status,
              name: "index_vendor_orders_on_fulfilment_status"

    add_check_constraint :vendor_orders,
                         "subtotal >= 0 AND commission_amount >= 0 AND vendor_earnings >= 0",
                         name: "vendor_orders_non_negative_amounts"

    add_check_constraint :vendor_orders,
                         "fulfilment_status IN (0, 1, 2, 3, 4)",
                         name: "vendor_orders_valid_fulfilment_status"

    add_check_constraint :vendor_orders,
                         "currency = 'INR'",
                         name: "vendor_orders_valid_currency"
  end
end
