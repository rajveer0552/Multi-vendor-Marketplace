# frozen_string_literal: true

FactoryBot.define do
  factory :inventory_reservation do
    association :inventory
    association :order_item

    quantity   { 1 }
    status     { :reserved }
    expires_at { 15.minutes.from_now }
  end
end
