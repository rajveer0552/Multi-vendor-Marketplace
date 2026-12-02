# frozen_string_literal: true

class CartItem < ApplicationRecord
  MAX_QUANTITY = 999

  belongs_to :cart
  belongs_to :product

  validates :product_id, uniqueness: { scope: :cart_id }

  validates :quantity,
            numericality: {
              only_integer: true,
              greater_than: 0,
              less_than_or_equal_to: MAX_QUANTITY
            }

  def unit_price
    product.price
  end

  def subtotal
    unit_price * quantity
  end

  def available_quantity
    product.inventory&.available_quantity || 0
  end

  def product_available?
    product.active? &&
      product.category.active? &&
      product.vendor_profile.approved?
  end

  def availability_error
    return "Product is no longer available" unless product_available?
    return "Product is out of stock" if available_quantity.zero?

    return "Only #{available_quantity} units are available" if quantity > available_quantity

    nil
  end

  def available?
    availability_error.nil?
  end
end
