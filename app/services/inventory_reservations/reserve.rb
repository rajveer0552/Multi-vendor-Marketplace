# frozen_string_literal: true

module InventoryReservations
  # Reserves stock for a set of order items within a transaction.
  # Locks inventory rows in ascending id order to prevent deadlocks.
  # Idempotent — skips items that already have an active reservation.
  #
  # Usage (call inside a transaction):
  #   InventoryReservations::Reserve.call(order_items: order.order_items)
  class Reserve
    RESERVATION_TTL = 15.minutes

    def self.call(order_items:)
      new(order_items: order_items).call
    end

    def initialize(order_items:)
      @order_items = order_items
    end

    def call
      # Sort by inventory_id ascending for deterministic lock ordering
      items_with_inventory = load_items_with_inventory

      # Lock all inventory rows in one shot (sorted by id)
      lock_inventories!(items_with_inventory.map { |i| i.product.inventory })

      items_with_inventory.each { |item| reserve_item!(item) }
    end

    private

    def load_items_with_inventory
      items = @order_items.is_a?(Array) ? @order_items : @order_items.includes(product: :inventory).to_a
      # Eager-load product and inventory if not already loaded
      items.each { |i| i.product.inventory }
      items.sort_by { |item| item.product.inventory.id }
    end

    def lock_inventories!(inventories)
      ids = inventories.map(&:id).sort
      Inventory.where(id: ids).lock("FOR UPDATE").load
    end

    def reserve_item!(order_item)
      # Idempotent — skip if already reserved
      return if order_item.inventory_reservation&.reserved?

      inventory = order_item.product.inventory
      quantity  = order_item.quantity

      if inventory.available_quantity < quantity
        raise ActiveRecord::RecordInvalid,
              build_stock_error(inventory, quantity)
      end

      inventory.update!(reserved_quantity: inventory.reserved_quantity + quantity)

      InventoryReservation.create!(
        inventory: inventory,
        order_item: order_item,
        quantity: quantity,
        status: :reserved,
        expires_at: RESERVATION_TTL.from_now
      )
    end

    def build_stock_error(inventory, quantity)
      product = inventory.product
      msg = "Insufficient stock for \"#{product.name}\": " \
            "requested #{quantity}, available #{inventory.available_quantity}"
      error_record = inventory
      error_record.errors.add(:base, msg)
      error_record
    end
  end
end
