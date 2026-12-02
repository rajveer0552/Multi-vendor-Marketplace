# frozen_string_literal: true

class BackfillProductInventories < ActiveRecord::Migration[7.1]
  def up
    execute <<~SQL
      INSERT INTO inventories (
        product_id,
        quantity,
        reserved_quantity,
        low_stock_threshold,
        created_at,
        updated_at
      )
      SELECT
        products.id,
        0,
        0,
        10,
        CURRENT_TIMESTAMP,
        CURRENT_TIMESTAMP
      FROM products
      WHERE NOT EXISTS (
        SELECT 1
        FROM inventories
        WHERE inventories.product_id = products.id
      )
    SQL
  end

  def down
    raise ActiveRecord::IrreversibleMigration
  end
end