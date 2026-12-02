# frozen_string_literal: true

module Inventories
  class AdjustStock
    MOVEMENT_TYPES = %w[stock_in stock_out].freeze

    def initialize(inventory:, actor:, attributes:)
      @inventory = inventory
      @actor = actor
      @attributes = attributes
    end

    def call
      @inventory.with_lock do
        validate_input!

        quantity_before = @inventory.quantity
        quantity_after = calculate_quantity

        @inventory.update!(quantity: quantity_after)

        create_movement!(quantity_before, quantity_after)

        @inventory
      end
    end

    private

    def movement_type
      @attributes[:movement_type].to_s
    end

    def quantity
      @attributes[:quantity].to_i
    end

    def reason
      @attributes[:reason].to_s.strip
    end

    def validate_input!
      validate_movement_type!
      validate_quantity!
      validate_reason!
      validate_available_stock!
    end

    def validate_movement_type!
      return if MOVEMENT_TYPES.include?(movement_type)

      invalid!("Invalid stock movement type")
    end

    def validate_quantity!
      value = @attributes[:quantity].to_s

      return if value.match?(/\A[1-9]\d*\z/) &&
                quantity <= Inventory::MAX_QUANTITY

      invalid!("Quantity must be a positive integer")
    end

    def validate_reason!
      return if reason.present? && reason.length <= 500

      invalid!("Reason must contain between 1 and 500 characters")
    end

    def validate_available_stock!
      return unless movement_type == "stock_out"
      return if quantity <= @inventory.available_quantity

      invalid!("Insufficient available stock")
    end

    def calculate_quantity
      if movement_type == "stock_in"
        @inventory.quantity + quantity
      else
        @inventory.quantity - quantity
      end
    end

    def create_movement!(quantity_before, quantity_after)
      @inventory.inventory_movements.create!(
        performed_by: @actor,
        movement_type: movement_type,
        quantity: quantity,
        quantity_before: quantity_before,
        quantity_after: quantity_after,
        reason: reason
      )
    end

    def invalid!(message)
      @inventory.errors.add(:base, message)

      raise ActiveRecord::RecordInvalid, @inventory
    end
  end
end
