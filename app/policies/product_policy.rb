# frozen_string_literal: true

class ProductPolicy < ApplicationPolicy
  def index?
    user&.admin? || user&.approved_vendor?
  end

  def show?
    return false unless user
    return true if user.admin?

    owns_product?
  end

  def create?
    user&.approved_vendor? == true
  end

  def update?
    owns_product?
  end

  def destroy?
    owns_product? && record.draft?
  end

  def deactivate?
    user&.admin? == true
  end

  private

  def owns_product?
    return false unless user&.approved_vendor?

    record.vendor_profile_id == user.vendor_profile.id
  end

  class Scope < ApplicationPolicy::Scope
    def resolve
      return scope.none unless user
      return scope.all if user.admin?
      return scope.none unless user.approved_vendor?

      scope.where(vendor_profile_id: user.vendor_profile.id)
    end
  end
end
