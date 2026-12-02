# frozen_string_literal: true

require "rails_helper"

RSpec.describe Products::Save do
  let(:product) { create(:product) }

  it "updates product attributes" do
    described_class.new(
      product: product,
      attributes: { name: "Updated Product" }
    ).call

    expect(product.reload.name).to eq("Updated Product")
  end

  it "creates a new product" do
    new_product = build(:product)

    described_class.new(
      product: new_product,
      attributes: {}
    ).call

    expect(new_product).to be_persisted
  end

  it "rejects invalid product attributes" do
    service = described_class.new(
      product: product,
      attributes: { price: -100 }
    )

    expect { service.call }.to raise_error(ActiveRecord::RecordInvalid)
  end

  it "preserves the original price after a failed update" do
    original_price = product.price
    service = described_class.new(product: product, attributes: { price: -100 })

    expect { service.call }.to raise_error(ActiveRecord::RecordInvalid)
    expect(product.reload.price).to eq(original_price)
  end
end
