# frozen_string_literal: true

class Order < ApplicationRecord
  belongs_to :customer, class_name: "User"
  has_many :order_items, dependent: :destroy
  has_many :vendor_orders, dependent: :destroy
  has_many :order_status_histories, dependent: :destroy
  has_one :payment, dependent: :restrict_with_error

  enum :order_status, {
    pending_payment: 0,
    confirmed: 1,
    processing: 2,
    partially_shipped: 3,
    shipped: 4,
    delivered: 5,
    cancelled: 6,
    expired: 7
  }, validate: true

  enum :payment_status, {
    payment_pending: 0,
    payment_processing: 1,
    payment_succeeded: 2,
    payment_failed: 3,
    partially_refunded: 4,
    refunded: 5
  }, validate: true

  validates :order_number,
            presence: true,
            uniqueness: true,
            length: { maximum: 32 }

  validates :currency,
            inclusion: { in: %w[INR] }

  validates :subtotal,
            :shipping_amount,
            :tax_amount,
            :discount_amount,
            :total_amount,
            presence: true,
            numericality: { greater_than_or_equal_to: 0 }

  validates :shipping_address, presence: true
  validates :billing_address,  presence: true

  validates :idempotency_key,
            uniqueness: { allow_nil: true },
            length: { maximum: 64, allow_nil: true }

  before_validation :assign_order_number, on: :create

  scope :for_customer, ->(user) { where(customer: user) }
  scope :recent, -> { order(created_at: :desc) }

  # Build an address snapshot hash from an Address record.
  def self.address_snapshot(address)
    {
      full_name: address.full_name,
      phone: address.phone,
      address_line_1: address.address_line_1,
      address_line_2: address.address_line_2,
      city: address.city,
      state: address.state,
      postal_code: address.postal_code,
      country: address.country
    }
  end

  private

  def assign_order_number
    return if order_number.present?

    self.order_number = generate_unique_order_number
  end

  def generate_unique_order_number
    loop do
      candidate = "ORD-#{Time.zone.today.strftime('%Y%m%d')}-#{SecureRandom.alphanumeric(6).upcase}"
      break candidate unless Order.exists?(order_number: candidate)
    end
  end
end
