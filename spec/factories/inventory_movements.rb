# frozen_string_literal: true

FactoryBot.define do
  factory :inventory_movement do
    association :inventory

    association :performed_by,
                factory: :user

    movement_type { :stock_in }
    quantity { 10 }
    quantity_before { 0 }
    quantity_after { 10 }
    reason { "Initial stock adjustment" }
  end
end
