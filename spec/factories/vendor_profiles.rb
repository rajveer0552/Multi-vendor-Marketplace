# frozen_string_literal: true

FactoryBot.define do
  factory :vendor_profile do
    association :user

    sequence(:business_name) { |n| "Business #{n}" }
    sequence(:store_name) { |n| "Marketplace Store #{n}" }
    sequence(:business_email) { |n| "business#{n}@example.com" }

    description { "A store selling quality marketplace products." }
    phone_number { "+919876543210" }
    address { "123 Market Road" }
    city { "Indore" }
    state { "Madhya Pradesh" }
    country { "India" }
    postal_code { "452001" }

    status { :pending }

    trait :approved do
      association :user, factory: %i[user vendor]
      association :reviewed_by, factory: %i[user admin]

      status { :approved }
      reviewed_at { Time.zone.parse("2026-11-27 10:00:00") }
    end

    trait :rejected do
      association :reviewed_by, factory: %i[user admin]

      status { :rejected }
      rejection_reason { "Business information is incomplete" }
      reviewed_at { Time.zone.parse("2026-11-27 10:00:00") }
    end
  end
end
