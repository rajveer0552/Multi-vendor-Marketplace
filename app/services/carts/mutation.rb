# frozen_string_literal: true

module Carts
  class Mutation
    def initialize(cart:)
      @cart = cart
    end

    def add(product_id:, quantity:)
      @cart.with_lock(requires_new: true) do
        product = Product.publicly_visible.find(product_id)
        item = @cart.cart_items.find_or_initialize_by(product: product)

        requested_quantity = parse_quantity!(quantity)
        total_quantity = (item.persisted? ? item.quantity : 0) +
                         requested_quantity

        save_item!(item, total_quantity)
      end
    end

    def update(item_id:, quantity:)
      @cart.with_lock(requires_new: true) do
        item = @cart.cart_items.find(item_id)

        save_item!(item, parse_quantity!(quantity))
      end
    end

    def remove(item_id:)
      @cart.with_lock(requires_new: true) do
        @cart.cart_items.find(item_id).destroy!
      end
    end

    def clear
      @cart.with_lock(requires_new: true) do
        @cart.cart_items.destroy_all
      end
    end

    private

    def save_item!(item, quantity)
      item.quantity = quantity

      validate_item!(item)

      item.save!
      item
    end

    def validate_item!(item)
      return unless item.valid?

      message = item.availability_error

      invalid!(message) if message
    end

    def parse_quantity!(value)
      return value.to_i if value.to_s.match?(/\A[1-9]\d{0,2}\z/)

      invalid!("Quantity must be an integer between 1 and 999")
    end

    def invalid!(message)
      @cart.errors.add(:base, message)

      raise ActiveRecord::RecordInvalid, @cart
    end
  end
end
