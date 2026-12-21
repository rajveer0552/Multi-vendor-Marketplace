# frozen_string_literal: true

class OrderItemSerializer
  def initialize(item)
    @item = item
  end

  def as_json(*)
    {
      id: @item.id,
      product_id: @item.product_id,
      vendor_profile_id: @item.vendor_profile_id,
      product_name: @item.product_name,
      sku: @item.sku,
      unit_price: @item.unit_price.to_s("F"),
      quantity: @item.quantity,
      line_total: @item.line_total.to_s("F"),
      currency: @item.currency
    }
  end
end
