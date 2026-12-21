# frozen_string_literal: true

class AddVendorOrderToOrderItems < ActiveRecord::Migration[7.1]
  def change
    add_reference :order_items, :vendor_order,
                  null: true,
                  foreign_key: true,
                  index: true
  end
end
