# frozen_string_literal: true

module Checkout
  # Creates an Order with OrderItems and reserves inventory atomically.
  # Idempotent via idempotency_key — returns the existing order if the key
  # has been used before.
  #
  # Usage:
  #   result = Checkout::PlaceOrder.call(
  #     customer:            current_user,
  #     shipping_address_id: params[:shipping_address_id],
  #     billing_address_id:  params[:billing_address_id],
  #     idempotency_key:     params[:idempotency_key]
  #   )
  #   result.order   # Order record
  #   result.errors  # Array of error strings
  class PlaceOrder
    ORDER_EXPIRY = 15.minutes

    Result = Data.define(:order, :errors) do
      def success?
        errors.empty?
      end
    end

    def self.call(customer:, shipping_address_id:, billing_address_id:, idempotency_key: nil)
      new(
        customer:,
        shipping_address_id:,
        billing_address_id:,
        idempotency_key:
      ).call
    end

    def initialize(customer:, shipping_address_id:, billing_address_id:, idempotency_key:)
      @customer            = customer
      @shipping_address_id = shipping_address_id
      @billing_address_id  = billing_address_id
      @idempotency_key     = idempotency_key
    end

    def call
      # Idempotency — return existing order if key already used
      if @idempotency_key.present?
        existing = Order.find_by(idempotency_key: @idempotency_key,
                                 customer: @customer)
        return Result.new(order: existing, errors: []) if existing
      end

      # Run checkout preview to validate and calculate prices
      preview_result = Checkout::PreviewService.call(
        customer: @customer,
        shipping_address_id: @shipping_address_id,
        billing_address_id: @billing_address_id
      )

      return Result.new(order: nil, errors: preview_result.errors) unless preview_result.success?

      preview = preview_result.preview
      order = nil

      ActiveRecord::Base.transaction do
        shipping_address = @customer.addresses.find(@shipping_address_id)
        billing_address  = @customer.addresses.find(@billing_address_id)

        order = Order.create!(
          customer: @customer,
          currency: preview[:currency],
          subtotal: preview[:subtotal],
          shipping_amount: preview[:shipping_amount],
          tax_amount: preview[:tax_amount],
          discount_amount: preview[:discount_amount],
          total_amount: preview[:total_amount],
          order_status: :pending_payment,
          payment_status: :payment_pending,
          shipping_address: Order.address_snapshot(shipping_address),
          billing_address: Order.address_snapshot(billing_address),
          idempotency_key: @idempotency_key,
          expires_at: ORDER_EXPIRY.from_now
        )

        preview[:line_items].each do |item|
          order.order_items.create!(
            product_id: item[:product_id],
            vendor_profile_id: item[:vendor_profile_id],
            product_name: item[:product_name],
            sku: item[:sku],
            unit_price: item[:unit_price],
            quantity: item[:quantity],
            line_total: item[:line_total],
            currency: item[:currency]
          )
        end

        # Reserve inventory — locks rows in deterministic order
        InventoryReservations::Reserve.call(order_items: order.order_items.includes(product: :inventory))

        # Split order items into per-vendor suborders
        Orders::SplitByVendor.call(order: order)

        # Record initial status history
        OrderStatusHistory.create!(
          order: order,
          actor: @customer,
          from_status: "none",
          to_status: "pending_payment",
          event: "order_placed"
        )

        # Clear the customer's cart
        @customer.cart&.cart_items&.destroy_all
      end

      Result.new(order: order.reload, errors: [])
    rescue ActiveRecord::RecordInvalid => e
      Result.new(order: nil, errors: [e.message])
    end
  end
end
