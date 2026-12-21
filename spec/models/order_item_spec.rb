# frozen_string_literal: true

require "rails_helper"

RSpec.describe OrderItem, type: :model do
  subject(:item) { build(:order_item) }

  describe "associations" do
    it { is_expected.to belong_to(:order) }
    it { is_expected.to belong_to(:product).optional }
    it { is_expected.to belong_to(:vendor_profile).optional }
  end

  describe "validations" do
    it { is_expected.to validate_presence_of(:product_name) }
    it { is_expected.to validate_length_of(:product_name).is_at_most(150) }
    it { is_expected.to validate_presence_of(:sku) }
    it { is_expected.to validate_length_of(:sku).is_at_most(50) }

    it "is valid with correct attributes" do
      expect(item).to be_valid
    end

    describe "unit_price" do
      it "rejects zero unit price" do
        item.unit_price = 0
        expect(item).not_to be_valid
      end

      it "rejects negative unit price" do
        item.unit_price = -1
        expect(item).not_to be_valid
      end
    end

    describe "quantity" do
      it "rejects zero quantity" do
        item.quantity = 0
        expect(item).not_to be_valid
      end

      it "rejects negative quantity" do
        item.quantity = -1
        expect(item).not_to be_valid
      end

      it "rejects decimal quantity" do
        item.quantity = 1.5
        expect(item).not_to be_valid
      end
    end

    describe "line_total calculation" do
      it "is valid when line_total equals unit_price × quantity" do
        item.unit_price = 100
        item.quantity   = 3
        item.line_total = 300
        expect(item).to be_valid
      end

      it "is invalid when line_total does not match" do
        item.unit_price = 100
        item.quantity   = 3
        item.line_total = 999
        expect(item).not_to be_valid
        expect(item.errors[:line_total]).to include("must equal unit_price × quantity")
      end
    end

    describe "currency" do
      it "accepts INR" do
        item.currency = "INR"
        expect(item).to be_valid
      end

      it "rejects other currencies" do
        item.currency = "USD"
        expect(item).not_to be_valid
      end
    end
  end
end
