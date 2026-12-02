# frozen_string_literal: true

FactoryBot.define do
  factory :inventory do
    association :product

    quantity { 0 }
    reserved_quantity { 0 }
    low_stock_threshold { 10 }

    initialize_with do
      product.inventory || new(product: product)
    end
  end
end
