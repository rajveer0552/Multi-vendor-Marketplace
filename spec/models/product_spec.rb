# frozen_string_literal: true

require "rails_helper"

RSpec.describe Product do
  subject(:product) { build(:product) }

  describe "associations" do
    it { is_expected.to belong_to(:vendor_profile) }
    it { is_expected.to belong_to(:category) }
  end

  describe "validations" do
    it { is_expected.to validate_presence_of(:name) }
    it { is_expected.to validate_presence_of(:sku) }
    it { is_expected.to validate_presence_of(:description) }
    it { is_expected.to validate_presence_of(:price) }

    it { is_expected.to validate_length_of(:name).is_at_most(150) }
    it { is_expected.to validate_length_of(:sku).is_at_most(50) }
    it { is_expected.to validate_length_of(:description).is_at_most(5000) }

    it "accepts valid product attributes" do
      expect(product).to be_valid
    end

    it "rejects zero price" do
      product.price = 0

      expect(product).not_to be_valid
    end

    it "rejects negative price" do
      product.price = -100

      expect(product).not_to be_valid
    end

    it "rejects unsupported currency" do
      product.currency = "USD"

      expect(product).not_to be_valid
    end

    it "normalizes SKU to uppercase" do
      product.sku = "  test-001  "

      expect(product.sku).to eq("TEST-001")
    end

    it "rejects invalid SKU characters" do
      product.sku = "TEST SKU!"

      expect(product).not_to be_valid
    end

    it "rejects duplicate SKU for the same vendor" do
      existing = create(:product)
      product.vendor_profile = existing.vendor_profile
      product.sku = existing.sku

      expect(product).not_to be_valid
    end

    it "allows the same SKU for different vendors" do
      existing = create(:product)
      product.sku = existing.sku

      expect(product).to be_valid
    end

    it "rejects products from unapproved vendors" do
      product.vendor_profile = create(:vendor_profile)

      expect(product).not_to be_valid
    end

    it "rejects active products in inactive categories" do
      product.status = :active
      product.category = build(:category, :inactive)

      expect(product).not_to be_valid
    end

    it "allows draft products in inactive categories" do
      product.category = build(:category, :inactive)

      expect(product).to be_valid
    end
  end

  describe "status" do
    it "defaults to draft" do
      expect(described_class.new).to be_draft
    end

    it "supports active status" do
      product.status = :active

      expect(product).to be_active
    end

    it "supports inactive status" do
      product.status = :inactive

      expect(product).to be_inactive
    end
  end
end
