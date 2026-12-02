# frozen_string_literal: true

class InventorySerializer
  ATTRIBUTES = %i[
    id
    product_id
    quantity
    reserved_quantity
    low_stock_threshold
    created_at
    updated_at
  ].freeze

  def initialize(inventory)
    @inventory = inventory
  end

  def as_json(*)
    @inventory.as_json(only: ATTRIBUTES).merge(
      available_quantity: @inventory.available_quantity,
      stock_status: @inventory.stock_status,
      product: product_details,
      vendor: vendor_details
    )
  end

  private

  def product_details
    product = @inventory.product

    {
      id: product.id,
      name: product.name,
      sku: product.sku,
      status: product.status
    }
  end

  def vendor_details
    vendor = @inventory.product.vendor_profile

    {
      id: vendor.id,
      store_name: vendor.store_name
    }
  end
end
