# frozen_string_literal: true

class CreateCartItems < ActiveRecord::Migration[7.1]
  def change
    create_table :cart_items do |t|
      t.references :cart, null: false, foreign_key: true
      t.references :product, null: false, foreign_key: true

      t.integer :quantity, null: false, default: 1

      t.timestamps
    end

    add_index :cart_items,
              %i[cart_id product_id],
              unique: true

    add_check_constraint :cart_items,
                         "quantity > 0 AND quantity <= 999",
                         name: "cart_items_valid_quantity"
  end
end