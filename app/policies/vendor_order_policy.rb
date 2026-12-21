# frozen_string_literal: true

class VendorOrderPolicy < ApplicationPolicy
  def index?
    approved_vendor? || admin?
  end

  def show?
    admin? || owns_vendor_order?
  end

  def advance?
    owns_vendor_order?
  end

  class Scope < ApplicationPolicy::Scope
    def resolve
      return scope.none unless user
      return scope.all if user.admin?
      return scope.none unless user.approved_vendor?

      scope.where(vendor_profile: user.vendor_profile)
    end
  end

  private

  def admin?
    user&.admin?
  end

  def approved_vendor?
    user&.approved_vendor?
  end

  def owns_vendor_order?
    return false unless user&.approved_vendor?

    record.vendor_profile_id == user.vendor_profile.id
  end
end
