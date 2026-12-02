# frozen_string_literal: true

class CreateInventories < ActiveRecord::Migration[7.1]
  def change
    create_table :inventories do |t|
      t.references :product,
                   null: false,
                   foreign_key: true,
                   index: { unique: true }

      t.integer :quantity, null: false, default: 0
      t.integer :reserved_quantity, null: false, default: 0
      t.integer :low_stock_threshold, null: false, default: 10

      t.timestamps
    end

    add_check_constraint :inventories,
                         "quantity >= 0",
                         name: "inventories_quantity_non_negative"

    add_check_constraint :inventories,
                         "reserved_quantity >= 0",
                         name: "inventories_reserved_non_negative"

    add_check_constraint :inventories,
                         "reserved_quantity <= quantity",
                         name: "inventories_reserved_within_quantity"

    add_check_constraint :inventories,
                         "low_stock_threshold >= 0",
                         name: "inventories_threshold_non_negative"
  end
end