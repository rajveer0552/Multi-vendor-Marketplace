# frozen_string_literal: true

class Cart < ApplicationRecord
  belongs_to :user

  has_many :cart_items, dependent: :destroy
  has_many :products, through: :cart_items

  validates :user_id, uniqueness: true

  validate :customer_user

  def total_quantity
    cart_items.sum(:quantity)
  end

  def subtotal
    cart_items.sum(BigDecimal("0"), &:subtotal)
  end

  private

  def customer_user
    return if user&.customer?

    errors.add(:user, "must be a customer")
  end
end
