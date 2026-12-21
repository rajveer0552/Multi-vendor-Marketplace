# frozen_string_literal: true

class OrderSerializer
  def initialize(order)
    @order = order
  end

  def as_json(*)
    {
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
      shipping_address: @order.shipping_address,
      billing_address: @order.billing_address,
      expires_at: @order.expires_at,
      created_at: @order.created_at,
      updated_at: @order.updated_at,
      items: @order.order_items.map { |i| OrderItemSerializer.new(i).as_json },
      status_history: @order.order_status_histories
                            .chronological
                            .map { |h| status_history_entry(h) }
    }
  end

  private

  def status_history_entry(entry)
    {
      from_status: entry.from_status,
      to_status: entry.to_status,
      event: entry.event,
      note: entry.note,
      created_at: entry.created_at
    }
  end
end
