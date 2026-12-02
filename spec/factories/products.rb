# frozen_string_literal: true

FactoryBot.define do
  factory :product do
    association :vendor_profile, factory: %i[vendor_profile approved]
    association :category

    sequence(:name) { |n| "Product #{n}" }
    sequence(:sku) { |n| "SKU-#{n}" }

    description { "A marketplace product description" }
    price { 499.99 }
    currency { "INR" }
    status { :draft }

    trait :active do
      status { :active }
    end

    trait :inactive do
      status { :inactive }
    end
  end
end
