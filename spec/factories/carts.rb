# frozen_string_literal: true

FactoryBot.define do
  factory :cart do
    association :user, role: :customer
  end
end
