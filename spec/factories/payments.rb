# frozen_string_literal: true

FactoryBot.define do
  factory :payment do
    association :order

    amount   { "590.00" }
    currency { "INR" }
    status   { :pending }
    provider { "stripe" }

    provider_metadata { {} }

    trait :processing do
      status { :processing }
    end

    trait :succeeded do
      status       { :succeeded }
      succeeded_at { Time.current }
    end

    trait :failed do
      status { :failed }
      failed_at { Time.current }
    end

    trait :with_provider_reference do
      sequence(:provider_reference) { |n| "pi_test_#{n}" }
    end
  end
end
