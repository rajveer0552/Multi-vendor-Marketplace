# frozen_string_literal: true

class CreateInventoryReservations < ActiveRecord::Migration[7.1]
  def change
    create_table :inventory_reservations do |t|
      t.references :inventory, null: false, foreign_key: true, index: true
      t.references :order_item, null: false, foreign_key: true, index: true

      t.integer :quantity,    null: false
      t.integer :status,      null: false, default: 0
      t.datetime :expires_at, null: false

      t.timestamps
    end

    # One reservation per order_item (idempotent)
    add_index :inventory_reservations, :order_item_id,
              unique: true,
              name: "index_inventory_reservations_on_order_item_id_unique"

    add_index :inventory_reservations, :status,
              name: "index_inventory_reservations_on_status"

    add_index :inventory_reservations, :expires_at,
              name: "index_inventory_reservations_on_expires_at"

    add_check_constraint :inventory_reservations,
                         "quantity > 0",
                         name: "inventory_reservations_positive_quantity"

    add_check_constraint :inventory_reservations,
                         "status IN (0, 1, 2, 3)",
                         name: "inventory_reservations_valid_status"
  end
end
