# frozen_string_literal: true

module Orders
  # Groups an order's items by vendor and creates VendorOrder records.
  # Must be called inside a transaction.
  class SplitByVendor
    COMMISSION_RATE = VendorOrder::DEFAULT_COMMISSION_RATE

    def self.call(order:)
      new(order: order).call
    end

    def initialize(order:)
      @order = order
    end

    def call
      grouped = @order.order_items
                      .includes(:vendor_profile)
                      .group_by(&:vendor_profile_id)

      grouped.each do |vendor_profile_id, items|
        create_vendor_order!(vendor_profile_id, items)
      end
    end

    private

    def create_vendor_order!(vendor_profile_id, items)
      subtotal = items.sum(BigDecimal("0")) { |i| BigDecimal(i.line_total.to_s) }
      commission_amount = (subtotal * COMMISSION_RATE).round(2)
      vendor_earnings   = subtotal - commission_amount

      vendor_order = VendorOrder.create!(
        order: @order,
        vendor_profile_id: vendor_profile_id,
        subtotal: subtotal,
        commission_rate: COMMISSION_RATE,
        commission_amount: commission_amount,
        vendor_earnings: vendor_earnings,
        currency: "INR",
        fulfilment_status: :pending
      )

      # Link items to their vendor suborder
      items.each { |item| item.update_columns(vendor_order_id: vendor_order.id) }
    end
  end
end
