# frozen_string_literal: true

class VendorOrder < ApplicationRecord
  DEFAULT_COMMISSION_RATE = BigDecimal("0.10")

  belongs_to :order
  belongs_to :vendor_profile
  has_many :order_items, dependent: :nullify

  enum :fulfilment_status, {
    pending: 0,
    processing: 1,
    shipped: 2,
    delivered: 3,
    cancelled: 4
  }, validate: true

  validates :subtotal, :commission_amount, :vendor_earnings,
            numericality: { greater_than_or_equal_to: 0 }

  validates :commission_rate,
            numericality: { greater_than_or_equal_to: 0, less_than_or_equal_to: 1 }

  validates :currency, inclusion: { in: %w[INR] }

  scope :for_vendor, ->(vendor_profile) { where(vendor_profile: vendor_profile) }
  scope :recent, -> { order(created_at: :desc) }
end
