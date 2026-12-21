# frozen_string_literal: true

class OrderItem < ApplicationRecord
  belongs_to :order
  belongs_to :product, optional: true
  belongs_to :vendor_profile, optional: true
  belongs_to :vendor_order, optional: true
  has_one :inventory_reservation, dependent: :destroy

  validates :product_name,
            presence: true,
            length: { maximum: 150 }

  validates :sku,
            presence: true,
            length: { maximum: 50 }

  validates :unit_price,
            presence: true,
            numericality: { greater_than: 0 }

  validates :quantity,
            presence: true,
            numericality: { only_integer: true, greater_than: 0 }

  validates :line_total,
            presence: true,
            numericality: { greater_than: 0 }

  validates :currency,
            inclusion: { in: %w[INR] }

  # Verify line_total == unit_price * quantity (BigDecimal safe)
  validate :line_total_matches_calculation

  private

  def line_total_matches_calculation
    return unless unit_price.present? && quantity.present? && line_total.present?

    expected = BigDecimal(unit_price.to_s) * quantity
    return if BigDecimal(line_total.to_s) == expected

    errors.add(:line_total, "must equal unit_price × quantity")
  end
end
