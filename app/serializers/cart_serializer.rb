# frozen_string_literal: true

class CartSerializer
  def initialize(cart)
    @cart = cart
  end

  def as_json(*)
    {
      id: @cart.id,
      currency: "INR",
      item_count: items.size,
      total_quantity: items.sum(&:quantity),
      subtotal: subtotal.to_s("F"),
      checkout_eligible: items.any? && items.all?(&:available?),
      items: items.map do |item|
        CartItemSerializer.new(item).as_json
      end
    }
  end

  private

  def items
    @items ||= @cart.cart_items
                    .includes(
                      product: [
                        :category,
                        :vendor_profile,
                        :inventory,
                        { images_attachments: :blob }
                      ]
                    )
                    .order(:id)
                    .to_a
  end

  def subtotal
    items.sum(BigDecimal("0"), &:subtotal)
  end
end
