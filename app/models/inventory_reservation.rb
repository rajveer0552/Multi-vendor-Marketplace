# frozen_string_literal: true

class InventoryReservation < ApplicationRecord
  RESERVATION_TTL = 15.minutes

  belongs_to :inventory
  belongs_to :order_item

  enum :status, {
    reserved: 0,
    consumed: 1,
    released: 2,
    expired: 3
  }, validate: true

  validates :quantity, numericality: { only_integer: true, greater_than: 0 }
  validates :expires_at, presence: true
  validates :order_item_id, uniqueness: true

  scope :active, -> { where(status: :reserved) }
  scope :expired_active, -> { active.where(expires_at: ..Time.current) }
end
