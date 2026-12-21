# frozen_string_literal: true

class Inventory < ApplicationRecord
  MAX_QUANTITY = 2_147_483_647

  belongs_to :product

  has_many :inventory_movements,
           dependent: :restrict_with_error

  has_many :inventory_reservations,
           dependent: :destroy

  validates :product_id, uniqueness: true

  validates :quantity,
            :reserved_quantity,
            :low_stock_threshold,
            numericality: {
              only_integer: true,
              greater_than_or_equal_to: 0,
              less_than_or_equal_to: MAX_QUANTITY
            }

  validate :reserved_quantity_within_stock

  scope :out_of_stock, lambda {
    where("quantity = reserved_quantity")
  }

  scope :low_stock, lambda {
    where("quantity > reserved_quantity")
      .where("quantity - reserved_quantity <= low_stock_threshold")
  }

  scope :in_stock, lambda {
    where("quantity - reserved_quantity > low_stock_threshold")
  }

  def available_quantity
    quantity - reserved_quantity
  end

  def out_of_stock?
    available_quantity.zero?
  end

  def low_stock?
    available_quantity.positive? &&
      available_quantity <= low_stock_threshold
  end

  def stock_status
    return "out_of_stock" if out_of_stock?
    return "low_stock" if low_stock?

    "in_stock"
  end

  private

  def reserved_quantity_within_stock
    return unless quantity.is_a?(Numeric)
    return unless reserved_quantity.is_a?(Numeric)
    return if reserved_quantity <= quantity

    errors.add(
      :reserved_quantity,
      "cannot exceed total stock"
    )
  end
end
