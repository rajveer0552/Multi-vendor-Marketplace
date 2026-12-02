# frozen_string_literal: true

require "rails_helper"

RSpec.describe Products::Destroy do
  let(:product) { create(:product, status: :draft) }

  it "deletes a draft product with empty inventory" do
    product

    expect do
      described_class.new(product: product).call
    end.to change(Product, :count).by(-1)
  end

  it "deletes the empty inventory with the product" do
    product

    expect do
      described_class.new(product: product).call
    end.to change(Inventory, :count).by(-1)
  end

  it "rejects products with stock" do
    product.inventory.update!(quantity: 10)

    expect do
      described_class.new(product: product).call
    end.to raise_error(ActiveRecord::RecordInvalid)
  end

  it "rejects products with movement history" do
    create(:inventory_movement, inventory: product.inventory)

    expect do
      described_class.new(product: product).call
    end.to raise_error(ActiveRecord::RecordInvalid)
  end

  it "rejects active products" do
    product.update!(status: :active)

    expect do
      described_class.new(product: product).call
    end.to raise_error(ActiveRecord::RecordInvalid)
  end
end
