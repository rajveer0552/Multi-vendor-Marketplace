# frozen_string_literal: true

class CreateOrders < ActiveRecord::Migration[7.1]
  def change
    create_table :orders do |t|
      # Customer — no cascade delete; preserve order history
      t.references :customer,
                   null: false,
                   foreign_key: { to_table: :users },
                   index: true

      # Unique human-readable order number e.g. ORD-20261221-XXXXX
      t.string :order_number, null: false, limit: 32

      t.string :currency, null: false, default: "INR", limit: 3

      # Monetary amounts — all in INR with consistent precision
      t.decimal :subtotal,         precision: 12, scale: 2, null: false, default: "0.00"
      t.decimal :shipping_amount,  precision: 12, scale: 2, null: false, default: "0.00"
      t.decimal :tax_amount,       precision: 12, scale: 2, null: false, default: "0.00"
      t.decimal :discount_amount,  precision: 12, scale: 2, null: false, default: "0.00"
      t.decimal :total_amount,     precision: 12, scale: 2, null: false, default: "0.00"

      # Enums stored as integers
      # order_status:  0=pending_payment 1=confirmed 2=processing 3=partially_shipped
      #                4=shipped 5=delivered 6=cancelled 7=expired
      t.integer :order_status, null: false, default: 0

      # payment_status: 0=pending 1=processing 2=succeeded 3=failed
      #                 4=partially_refunded 5=refunded
      t.integer :payment_status, null: false, default: 0

      # Address snapshots stored as JSONB — immutable record of delivery info at time of order
      t.jsonb :shipping_address, null: false, default: {}
      t.jsonb :billing_address,  null: false, default: {}

      # Idempotency key — prevents duplicate order creation from retried requests
      t.string :idempotency_key, limit: 64

      # When the unpaid order expires and stock should be released
      t.datetime :expires_at

      t.timestamps
    end

    add_index :orders, :order_number, unique: true,
              name: "index_orders_on_order_number"

    add_index :orders, :idempotency_key, unique: true,
              where: "idempotency_key IS NOT NULL",
              name: "index_orders_on_idempotency_key"

    add_index :orders, %i[customer_id order_status],
              name: "index_orders_on_customer_id_and_order_status"

    add_index :orders, %i[customer_id created_at],
              name: "index_orders_on_customer_id_and_created_at"

    add_index :orders, :order_status,
              name: "index_orders_on_order_status"

    add_index :orders, :payment_status,
              name: "index_orders_on_payment_status"

    # Check constraints
    add_check_constraint :orders,
                         "currency = 'INR'",
                         name: "orders_valid_currency"

    add_check_constraint :orders,
                         "subtotal >= 0 AND shipping_amount >= 0 AND tax_amount >= 0 AND discount_amount >= 0 AND total_amount >= 0",
                         name: "orders_non_negative_amounts"

    add_check_constraint :orders,
                         "order_status IN (0, 1, 2, 3, 4, 5, 6, 7)",
                         name: "orders_valid_order_status"

    add_check_constraint :orders,
                         "payment_status IN (0, 1, 2, 3, 4, 5)",
                         name: "orders_valid_payment_status"
  end
end
