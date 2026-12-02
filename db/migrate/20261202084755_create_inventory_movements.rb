# frozen_string_literal: true

class CreateInventoryMovements < ActiveRecord::Migration[7.1]
  def change
    create_table :inventory_movements do |t|
      t.references :inventory, null: false, foreign_key: true

      t.references :performed_by,
                   null: false,
                   foreign_key: { to_table: :users }

      t.integer :movement_type, null: false
      t.integer :quantity, null: false
      t.integer :quantity_before, null: false
      t.integer :quantity_after, null: false
      t.string :reason, null: false, limit: 500

      t.timestamps
    end

    add_index :inventory_movements,
              %i[inventory_id created_at]

    add_check_constraint :inventory_movements,
                         "quantity > 0",
                         name: "inventory_movements_positive_quantity"

    add_check_constraint :inventory_movements,
                         "quantity_before >= 0 AND quantity_after >= 0",
                         name: "inventory_movements_non_negative_stock"

    add_check_constraint :inventory_movements,
                         "movement_type IN (0, 1)",
                         name: "inventory_movements_valid_type"

    add_check_constraint :inventory_movements,
                         "(movement_type = 0 AND quantity_after = quantity_before + quantity) OR " \
                         "(movement_type = 1 AND quantity_after = quantity_before - quantity)",
                         name: "inventory_movements_consistent_quantity"
  end
end