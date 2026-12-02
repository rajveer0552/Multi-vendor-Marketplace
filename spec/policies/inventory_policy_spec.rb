# frozen_string_literal: true

require "rails_helper"

RSpec.describe InventoryPolicy do
  let(:inventory) { create(:inventory) }
  let(:owner) { inventory.product.vendor_profile.user }
  let(:other_vendor) { create(:vendor_profile, :approved).user }
  let(:admin) { create(:user, role: :admin) }
  let(:customer) { create(:user, role: :customer) }

  describe "#show?" do
    it "allows the product owner" do
      expect(described_class.new(owner, inventory).show?).to be true
    end

    it "allows admins" do
      expect(described_class.new(admin, inventory).show?).to be true
    end

    it "rejects other vendors" do
      expect(described_class.new(other_vendor, inventory).show?).to be false
    end

    it "rejects customers" do
      expect(described_class.new(customer, inventory).show?).to be false
    end
  end

  describe "#adjust?" do
    it "allows the product owner" do
      expect(described_class.new(owner, inventory).adjust?).to be true
    end

    it "rejects admins" do
      expect(described_class.new(admin, inventory).adjust?).to be false
    end

    it "rejects other vendors" do
      expect(described_class.new(other_vendor, inventory).adjust?).to be false
    end

    it "rejects customers" do
      expect(described_class.new(customer, inventory).adjust?).to be false
    end
  end

  describe "#update?" do
    it "allows the product owner" do
      expect(described_class.new(owner, inventory).update?).to be true
    end

    it "rejects admins" do
      expect(described_class.new(admin, inventory).update?).to be false
    end
  end

  describe "Scope" do
    let!(:other_inventory) { create(:inventory) }

    it "returns only the vendor's inventory" do
      result = described_class::Scope.new(owner, Inventory).resolve

      expect(result).to contain_exactly(inventory)
    end

    it "returns all inventories for admins" do
      inventory

      result = described_class::Scope.new(admin, Inventory).resolve

      expect(result).to contain_exactly(inventory, other_inventory)
    end

    it "returns no inventories for customers" do
      result = described_class::Scope.new(customer, Inventory).resolve

      expect(result).to be_empty
    end
  end
end
