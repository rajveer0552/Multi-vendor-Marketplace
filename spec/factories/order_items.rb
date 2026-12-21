# frozen_string_literal: true

FactoryBot.define do
  factory :order_item do
    association :order
    association :product, :active
    association :vendor_profile, factory: %i[vendor_profile approved]

    product_name { "Test Product" }
    sku          { "SKU-001" }
    unit_price   { "500.00" }
    quantity     { 1 }
    line_total   { "500.00" }
    currency     { "INR" }
  end
end
