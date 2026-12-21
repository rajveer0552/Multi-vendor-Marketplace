# frozen_string_literal: true

class Payment < ApplicationRecord
  belongs_to :order
  has_many :payment_attempts, dependent: :destroy

  enum :status, {
    pending: 0,
    processing: 1,
    succeeded: 2,
    failed: 3,
    cancelled: 4
  }, validate: true

  validates :amount,   numericality: { greater_than: 0 }
  validates :currency, inclusion: { in: %w[INR] }
  validates :provider, presence: true

  validates :provider_reference,
            uniqueness: { allow_nil: true }

  validates :idempotency_key,
            uniqueness: { allow_nil: true },
            length: { maximum: 64, allow_nil: true }

  scope :recent, -> { order(created_at: :desc) }

  def succeeded?
    status == "succeeded"
  end

  def retryable?
    %w[pending failed].include?(status)
  end
end
