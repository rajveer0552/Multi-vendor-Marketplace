# frozen_string_literal: true

FactoryBot.define do
  factory :vendor_order do
    association :order
    association :vendor_profile, factory: %i[vendor_profile approved]

    subtotal          { "500.00" }
    commission_rate   { "0.1000" }
    commission_amount { "50.00" }
    vendor_earnings   { "450.00" }
    currency          { "INR" }
    fulfilment_status { :pending }
  end
end
