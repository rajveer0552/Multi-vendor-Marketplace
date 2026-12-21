# frozen_string_literal: true

class OrderPolicy < ApplicationPolicy
  def index?
    customer?
  end

  def show?
    owns_order?
  end

  def checkout_preview?
    customer?
  end

  def create?
    customer?
  end

  def create_payment?
    owns_order?
  end

  def show_payment?
    owns_order?
  end

  def cancel?
    return false unless owns_order?

    # Customers can only cancel pending_payment or confirmed orders
    %w[pending_payment confirmed].include?(record.order_status)
  end

  def admin_index?
    user&.admin?
  end

  def admin_show?
    user&.admin?
  end

  def admin_transition?
    user&.admin?
  end

  def admin_update_payment_status?
    user&.admin?
  end

  class Scope < ApplicationPolicy::Scope
    def resolve
      return scope.none unless user&.customer?

      scope.where(customer: user)
    end
  end

  private

  def customer?
    user&.customer?
  end

  def owns_order?
    customer? && record.customer_id == user.id
  end
end
