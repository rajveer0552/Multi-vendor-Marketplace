# frozen_string_literal: true

class StripeEvent < ApplicationRecord
  enum :status, {
    pending: 0,
    processed: 1,
    failed: 2,
    ignored: 3
  }, validate: true

  validates :stripe_event_id, presence: true, uniqueness: true
  validates :event_type, presence: true

  scope :recent, -> { order(created_at: :desc) }
end
