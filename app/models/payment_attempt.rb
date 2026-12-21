# frozen_string_literal: true

class PaymentAttempt < ApplicationRecord
  belongs_to :payment

  enum :status, {
    pending: 0,
    processing: 1,
    succeeded: 2,
    failed: 3,
    cancelled: 4
  }, validate: true

  validates :amount,   numericality: { greater_than: 0 }
  validates :currency, inclusion: { in: %w[INR] }
  validates :attempted_at, presence: true

  scope :recent, -> { order(attempted_at: :desc) }
end
