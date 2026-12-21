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
