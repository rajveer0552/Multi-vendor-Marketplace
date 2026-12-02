# frozen_string_literal: true

class CategoryPolicy < ApplicationPolicy
  def index?
    user.present?
  end

  def show?
    user.present? && (user.admin? || record.active?)
  end

  def create?
    user&.admin? == true
  end

  def update?
    create?
  end

  class Scope < ApplicationPolicy::Scope
    def resolve
      return scope.none unless user
      return scope.all if user.admin?

      scope.active
    end
  end
end
