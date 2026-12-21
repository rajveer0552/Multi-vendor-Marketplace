# frozen_string_literal: true

module InventoryReservations
  # Releases reserved stock back to available, marking reservation as released.
  # Idempotent — no-op if already released/consumed/expired.
  class Release
    def self.call(order_items:)
      new(order_items: order_items).call
    end

    def initialize(order_items:)
      @order_items = order_items
    end

    def call
      @order_items.each { |item| release_item!(item) }
    end

    private

    def release_item!(order_item)
      reservation = order_item.inventory_reservation
      return unless reservation&.reserved?

      inventory = reservation.inventory
      inventory.with_lock do
        new_reserved = [inventory.reserved_quantity - reservation.quantity, 0].max
        inventory.update!(reserved_quantity: new_reserved)
        reservation.update!(status: :released)
      end
    end
  end
end
