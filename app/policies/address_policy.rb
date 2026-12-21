# frozen_string_literal: true

class AddressPolicy < ApplicationPolicy
  def index?
    customer?
  end

  def show?
    owns_address?
  end

  def create?
    customer?
  end

  def update?
    owns_address?
  end

  def destroy?
    owns_address?
  end

  def set_default_shipping?
    owns_address?
  end

  def set_default_billing?
    owns_address?
  end

  class Scope < ApplicationPolicy::Scope
    def resolve
      return scope.none unless user&.customer?

      scope.where(user: user)
    end
  end

  private

  def customer?
    user&.customer?
  end

  def owns_address?
    customer? && record.user_id == user.id
  end
end
