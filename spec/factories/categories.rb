# frozen_string_literal: true

FactoryBot.define do
  factory :category do
    sequence(:name) { |n| "Category #{n}" }
    description { "Marketplace product category" }
    active { true }

    trait :inactive do
      active { false }
    end
  end
end
