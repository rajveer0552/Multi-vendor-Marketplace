# frozen_string_literal: true

FactoryBot.define do
  factory :cart_item do
    association :cart
    association :product, :active

    quantity { 1 }
  end
end
