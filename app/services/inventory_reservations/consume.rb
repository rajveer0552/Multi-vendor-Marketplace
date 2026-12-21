# frozen_string_literal: true

module InventoryReservations
  # Converts reserved stock to consumed (deducted from total).
  # Called after successful payment confirmation.
  # Idempotent — no-op if already consumed.
  class Consume
    def self.call(order_items:)
      new(order_items: order_items).call
    end

    def initialize(order_items:)
      @order_items = order_items
    end

    def call
      @order_items.each { |item| consume_item!(item) }
    end

    private

    def consume_item!(order_item)
      reservation = order_item.inventory_reservation
      return unless reservation&.reserved?

      inventory = reservation.inventory
      inventory.with_lock do
        new_quantity         = inventory.quantity - reservation.quantity
        new_reserved         = inventory.reserved_quantity - reservation.quantity

        inventory.update!(
          quantity: new_quantity,
          reserved_quantity: [new_reserved, 0].max
        )
        reservation.update!(status: :consumed)
      end
    end
  end
end
