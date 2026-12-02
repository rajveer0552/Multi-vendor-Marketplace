# frozen_string_literal: true

class InventoryPolicy < ApplicationPolicy
  def index?
    user&.admin? || user&.approved_vendor?
  end

  def show?
    user&.admin? || owns_inventory?
  end

  def adjust?
    owns_inventory?
  end

  def update?
    owns_inventory?
  end

  def movements?
    show?
  end

  private

  def owns_inventory?
    return false unless user&.approved_vendor?

    record.product.vendor_profile_id == user.vendor_profile.id
  end

  class Scope < ApplicationPolicy::Scope
    def resolve
      return scope.none unless user
      return scope.all if user.admin?
      return scope.none unless user.approved_vendor?

      vendor_inventories
    end

    private

    def vendor_inventories
      scope.joins(:product).where(
        products: {
          vendor_profile_id: user.vendor_profile.id
        }
      )
    end
  end
end
