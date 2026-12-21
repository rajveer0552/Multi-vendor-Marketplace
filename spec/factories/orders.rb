# frozen_string_literal: true

FactoryBot.define do
  factory :order do
    association :customer, factory: %i[user]

    currency        { "INR" }
    subtotal        { "500.00" }
    shipping_amount { "0.00" }
    tax_amount      { "90.00" }
    discount_amount { "0.00" }
    total_amount    { "590.00" }

    order_status   { :pending_payment }
    payment_status { :payment_pending }

    shipping_address do
      {
        full_name: "Test User",
        phone: "9876543210",
        address_line_1: "123 Test Street",
        address_line_2: nil,
        city: "Mumbai",
        state: "Maharashtra",
        postal_code: "400001",
        country: "IN"
      }
    end

    billing_address do
      {
        full_name: "Test User",
        phone: "9876543210",
        address_line_1: "123 Test Street",
        address_line_2: nil,
        city: "Mumbai",
        state: "Maharashtra",
        postal_code: "400001",
        country: "IN"
      }
    end

    trait :confirmed do
      order_status   { :confirmed }
      payment_status { :payment_succeeded }
    end

    trait :cancelled do
      order_status { :cancelled }
    end

    trait :with_idempotency_key do
      sequence(:idempotency_key) { |n| "idempotency-key-#{n}" }
    end
  end
end
