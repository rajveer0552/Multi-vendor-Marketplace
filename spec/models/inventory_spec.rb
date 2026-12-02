# frozen_string_literal: true

require "rails_helper"

RSpec.describe Inventory, type: :model do
  subject(:inventory) { build(:inventory) }

  describe "associations" do
    it { is_expected.to belong_to(:product) }

    it do
      expect(inventory).to have_many(:inventory_movements)
        .dependent(:restrict_with_error)
    end
  end

  describe "validations" do
    it do
      expect(inventory).to validate_numericality_of(:quantity)
        .only_integer
        .is_greater_than_or_equal_to(0)
    end

    it do
      expect(inventory).to validate_numericality_of(:reserved_quantity)
        .only_integer
        .is_greater_than_or_equal_to(0)
    end

    it do
      expect(inventory).to validate_numericality_of(:low_stock_threshold)
        .only_integer
        .is_greater_than_or_equal_to(0)
    end

    it "rejects reserved stock greater than total stock" do
      inventory.quantity = 10
      inventory.reserved_quantity = 11

      expect(inventory).not_to be_valid
    end
  end

  describe "#available_quantity" do
    it "subtracts reserved stock from total stock" do
      inventory.quantity = 100
      inventory.reserved_quantity = 20

      expect(inventory.available_quantity).to eq(80)
    end
  end

  describe "#stock_status" do
    it "returns in stock above the threshold" do
      inventory.quantity = 50

      expect(inventory.stock_status).to eq("in_stock")
    end

    it "returns low stock at the threshold" do
      inventory.quantity = 10

      expect(inventory.stock_status).to eq("low_stock")
    end

    it "returns out of stock when no stock is available" do
      inventory.quantity = 0

      expect(inventory.stock_status).to eq("out_of_stock")
    end

    it "returns out of stock when all stock is reserved" do
      inventory.quantity = 20
      inventory.reserved_quantity = 20

      expect(inventory.stock_status).to eq("out_of_stock")
    end
  end

  describe "automatic creation" do
    it "creates inventory when a product is created" do
      product = create(:product)

      expect(product.inventory).to be_persisted
      expect(product.inventory.quantity).to eq(0)
    end
  end

  describe "scopes" do
    let!(:available) { create(:inventory, quantity: 50) }
    let!(:low) { create(:inventory, quantity: 5) }
    let!(:empty) { create(:inventory, quantity: 0) }

    it "returns in-stock inventories" do
      expect(described_class.in_stock).to contain_exactly(available)
    end

    it "returns low-stock inventories" do
      expect(described_class.low_stock).to contain_exactly(low)
    end

    it "returns out-of-stock inventories" do
      expect(described_class.out_of_stock).to contain_exactly(empty)
    end
  end
end
