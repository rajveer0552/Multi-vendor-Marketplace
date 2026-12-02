# frozen_string_literal: true

class InventoryMovement < ApplicationRecord
  belongs_to :inventory

  belongs_to :performed_by,
             class_name: "User"

  enum :movement_type,
       {
         stock_in: 0,
         stock_out: 1
       },
       validate: true

  validates :quantity,
            numericality: {
              only_integer: true,
              greater_than: 0,
              less_than_or_equal_to: Inventory::MAX_QUANTITY
            }

  validates :quantity_before,
            :quantity_after,
            numericality: {
              only_integer: true,
              greater_than_or_equal_to: 0,
              less_than_or_equal_to: Inventory::MAX_QUANTITY
            }

  validates :reason,
            presence: true,
            length: { maximum: 500 }

  validate :consistent_quantity

  private

  def consistent_quantity
    return unless [quantity, quantity_before, quantity_after].all?(Numeric)

    expected_quantity =
      if stock_in?
        quantity_before + quantity
      elsif stock_out?
        quantity_before - quantity
      end

    return if expected_quantity == quantity_after

    errors.add(:quantity_after, "does not match the movement")
  end
end
