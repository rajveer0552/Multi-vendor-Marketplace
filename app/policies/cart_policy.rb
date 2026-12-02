# frozen_string_literal: true

class CartPolicy < ApplicationPolicy
  def show?
    owns_cart?
  end

  def update?
    owns_cart?
  end

  def clear?
    owns_cart?
  end

  private

  def owns_cart?
    user&.customer? && record.user_id == user.id
  end
end
