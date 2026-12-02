# frozen_string_literal: true

require "rails_helper"

RSpec.describe CartItem, type: :model do
  subject(:cart_item) { build(:cart_item) }

  describe "associations" do
    it { is_expected.to belong_to(:cart) }
    it { is_expected.to belong_to(:product) }
  end

  describe "validations" do
    it do
      expect(cart_item).to validate_numericality_of(:quantity)
        .only_integer
        .is_greater_than(0)
        .is_less_than_or_equal_to(999)
    end

    it do
      expect(cart_item).to validate_uniqueness_of(:product_id)
        .scoped_to(:cart_id)
    end
  end

  describe "#subtotal" do
    it "multiplies the current price by quantity" do
      cart_item.product.price = 499.99
      cart_item.quantity = 2

      expect(cart_item.subtotal).to eq(BigDecimal("999.98"))
    end
  end

  describe "#available?" do
    let(:product) { create(:product, :active) }
    let(:item) { create(:cart_item, product: product, quantity: 2) }

    it "returns true when sufficient stock is available" do
      product.inventory.update!(quantity: 10)

      expect(item).to be_available
    end

    it "returns false for an out-of-stock product" do
      expect(item).not_to be_available
    end

    it "returns false for insufficient stock" do
      product.inventory.update!(quantity: 1)

      expect(item).not_to be_available
    end

    it "returns false for an inactive product" do
      product.inventory.update!(quantity: 10)
      product.update!(status: :inactive)

      expect(item).not_to be_available
    end

    it "returns false for an inactive category" do
      product.inventory.update!(quantity: 10)
      product.category.update!(active: false)

      expect(item).not_to be_available
    end

    it "excludes reserved inventory" do
      product.inventory.update!(quantity: 10, reserved_quantity: 9)

      expect(item).not_to be_available
    end
  end
end
