# frozen_string_literal: true

class VendorOrderSerializer
  def initialize(vendor_order, include_customer_shipping: false)
    @vo = vendor_order
    @include_customer_shipping = include_customer_shipping
  end

  def as_json(*)
    data = {
      id: @vo.id,
      order_id: @vo.order_id,
      order_number: @vo.order.order_number,
      vendor_profile_id: @vo.vendor_profile_id,
      currency: @vo.currency,
      subtotal: @vo.subtotal.to_s("F"),
      commission_rate: @vo.commission_rate.to_s("F"),
      commission_amount: @vo.commission_amount.to_s("F"),
      vendor_earnings: @vo.vendor_earnings.to_s("F"),
      fulfilment_status: @vo.fulfilment_status,
      tracking_number: @vo.tracking_number,
      carrier: @vo.carrier,
      shipped_at: @vo.shipped_at,
      delivered_at: @vo.delivered_at,
      created_at: @vo.created_at,
      items: @vo.order_items.map { |i| OrderItemSerializer.new(i).as_json }
    }

    # Only expose the shipping address when the vendor needs to fulfil the order.
    # Billing address and customer personal details beyond delivery are not exposed.
    data[:shipping_address] = @vo.order.shipping_address if @include_customer_shipping

    data
  end
end
