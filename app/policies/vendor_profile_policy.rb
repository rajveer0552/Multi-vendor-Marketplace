# frozen_string_literal: true

class VendorProfilePolicy < ApplicationPolicy
  def show?
    return false unless user

    user.admin? || record.user_id == user.id
  end

  def create?
    user.present? && user.customer?
  end

  def index?
    user.present? && user.admin?
  end

  def approve?
    user.present? && user.admin?
  end

  def reject?
    user.present? && user.admin?
  end

  class Scope < ApplicationPolicy::Scope
    def resolve
      return scope.none unless user
      return scope.all if user.admin?

      scope.where(user_id: user.id)
    end
  end
end
