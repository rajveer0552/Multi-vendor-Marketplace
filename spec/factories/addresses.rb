# frozen_string_literal: true

FactoryBot.define do
  factory :address do
    association :user, role: :customer

    full_name     { Faker::Name.name.first(100) }
    phone         { "9#{Faker::Number.number(digits: 9)}" }
    address_line_1 { Faker::Address.street_address.first(255) }
    address_line_2 { nil }
    city          { Faker::Address.city.first(100) }
    state         { "Maharashtra" }
    postal_code   { Faker::Number.number(digits: 6).to_s }
    country       { "IN" }
    default_shipping { false }
    default_billing  { false }

    trait :default_shipping do
      default_shipping { true }
    end

    trait :default_billing do
      default_billing { true }
    end

    trait :both_defaults do
      default_shipping { true }
      default_billing  { true }
    end
  end
end
