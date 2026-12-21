# frozen_string_literal: true

module Checkout
  # Validates a customer's cart and builds an order preview.
  # Does NOT persist any records — persistence and stock reservation
  # happen in Day 10's PlaceOrder service.
  #
  # Usage:
  #   result = Checkout::PreviewService.call(customer:, shipping_address_id:, billing_address_id:)
  #   result.preview  # hash of order preview data
  #   result.errors   # array of validation error messages
  class PreviewService
    # Flat INR shipping and tax rates — will be configurable in a later milestone
    SHIPPING_AMOUNT = BigDecimal("0")     # Free shipping for now
    TAX_RATE        = BigDecimal("0.18")  # 18% GST — stored as a snapshot
    CURRENCY        = "INR"

    Result = Data.define(:preview, :errors) do
      def success?
        errors.empty?
      end
    end

    def self.call(customer:, shipping_address_id:, billing_address_id:)
      new(customer:, shipping_address_id:, billing_address_id:).call
    end

    def initialize(customer:, shipping_address_id:, billing_address_id:)
      @customer            = customer
      @shipping_address_id = shipping_address_id
      @billing_address_id  = billing_address_id
      @errors              = []
    end

    def call
      shipping_address = resolve_address(@shipping_address_id, "Shipping")
      billing_address  = resolve_address(@billing_address_id,  "Billing")

      cart  = @customer.cart
      items = load_cart_items(cart)

      validate_items!(items)

      return Result.new(preview: nil, errors: @errors) if @errors.any?

      preview = build_preview(items, shipping_address, billing_address)

      Result.new(preview: preview, errors: [])
    end

    private

    def resolve_address(address_id, label)
      return nil if @errors.any?

      address = @customer.addresses.find_by(id: address_id)

      unless address
        @errors << "#{label} address not found"
        return nil
      end

      address
    end

    def load_cart_items(cart)
      return [] unless cart

      cart.cart_items
          .includes(product: %i[category vendor_profile inventory])
          .order(:id)
    end

    def validate_items!(items)
      if items.empty?
        @errors << "Your cart is empty"
        return
      end

      items.each { |item| validate_item!(item) }
    end

    def validate_item!(item)
      product = item.product

      unless product.active?
        @errors << "\"#{product.name}\" is no longer available"
        return
      end

      unless product.vendor_profile.approved?
        @errors << "\"#{product.name}\" is from a vendor that is no longer active"
        return
      end

      unless product.category.active?
        @errors << "\"#{product.name}\" belongs to an inactive category"
        return
      end

      available = product.inventory&.available_quantity || 0
      return unless item.quantity > available

      @errors << "Only #{available} unit(s) of \"#{product.name}\" are available"
    end

    def build_preview(items, shipping_address, billing_address)
      line_items = items.map { |item| build_line_item(item) }

      subtotal        = line_items.sum(BigDecimal("0")) { |i| i[:line_total] }
      tax_amount      = (subtotal * TAX_RATE).round(2)
      shipping_amount = SHIPPING_AMOUNT
      discount_amount = BigDecimal("0")
      total_amount    = subtotal + tax_amount + shipping_amount - discount_amount

      {
        currency: CURRENCY,
        line_items: line_items.map do |i|
          i.merge(
            line_total: format("%.2f", i[:line_total]),
            unit_price: format("%.2f", i[:unit_price])
          )
        end,
        subtotal: format("%.2f", subtotal),
        shipping_amount: format("%.2f", shipping_amount),
        tax_amount: format("%.2f", tax_amount),
        tax_rate: TAX_RATE.to_s("F"),
        discount_amount: format("%.2f", discount_amount),
        total_amount: format("%.2f", total_amount),
        shipping_address: Order.address_snapshot(shipping_address),
        billing_address: Order.address_snapshot(billing_address)
      }
    end

    def build_line_item(item)
      product    = item.product
      unit_price = BigDecimal(product.price.to_s)
      line_total = unit_price * item.quantity

      {
        product_id: product.id,
        product_name: product.name,
        sku: product.sku,
        vendor_profile_id: product.vendor_profile_id,
        store_name: product.vendor_profile.store_name,
        quantity: item.quantity,
        unit_price: unit_price,
        line_total: line_total,
        currency: product.currency
      }
    end
  end
end
