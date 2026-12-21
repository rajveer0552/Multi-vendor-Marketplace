# frozen_string_literal: true

class AdminOrderSerializer
  def initialize(order, full: false)
    @order = order
    @full  = full
  end

  def as_json(*)
    data = {
      id: @order.id,
      order_number: @order.order_number,
      currency: @order.currency,
      subtotal: @order.subtotal.to_s("F"),
      shipping_amount: @order.shipping_amount.to_s("F"),
      tax_amount: @order.tax_amount.to_s("F"),
      discount_amount: @order.discount_amount.to_s("F"),
      total_amount: @order.total_amount.to_s("F"),
      order_status: @order.order_status,
      payment_status: @order.payment_status,
      expires_at: @order.expires_at,
      created_at: @order.created_at,
      updated_at: @order.updated_at,
      customer: customer_summary,
      item_count: @order.order_items.size,
      vendor_order_count: @order.vendor_orders.size
    }

    if @full
      data[:shipping_address]  = @order.shipping_address
      data[:billing_address]   = @order.billing_address
      data[:items]             = @order.order_items.map { |i| OrderItemSerializer.new(i).as_json }
      data[:vendor_orders]     = @order.vendor_orders.map { |vo| vendor_order_summary(vo) }
      data[:status_history]    = @order.order_status_histories
                                       .chronological
                                       .map { |h| history_entry(h) }
    end

    data
  end

  private

  def customer_summary
    return nil unless @order.customer

    {
      id: @order.customer.id,
      email: @order.customer.email,
      full_name: @order.customer.full_name
    }
  end

  def vendor_order_summary(vord)
    {
      id: vord.id,
      vendor_profile_id: vord.vendor_profile_id,
      fulfilment_status: vord.fulfilment_status,
      subtotal: vord.subtotal.to_s("F"),
      vendor_earnings: vord.vendor_earnings.to_s("F"),
      tracking_number: vord.tracking_number
    }
  end

  def history_entry(entry)
    {
      from_status: entry.from_status,
      to_status: entry.to_status,
      event: entry.event,
      note: entry.note,
      actor_email: entry.actor&.email,
      created_at: entry.created_at
    }
  end
end
