# frozen_string_literal: true

require "rails_helper"

RSpec.describe ProductPolicy do
  let(:product) { create(:product) }
  let(:owner) { product.vendor_profile.user }
  let(:other_vendor) { create(:vendor_profile, :approved).user }
  let(:admin) { create(:user, :admin) }
  let(:customer) { create(:user) }

  describe "#create?" do
    it "allows approved vendors" do
      expect(described_class.new(owner, Product).create?).to be(true)
    end

    it "denies customers" do
      expect(described_class.new(customer, Product).create?).to be(false)
    end

    it "denies admins" do
      expect(described_class.new(admin, Product).create?).to be(false)
    end

    it "denies vendors without approved profiles" do
      vendor = create(:user, :vendor)

      expect(described_class.new(vendor, Product).create?).to be(false)
    end
  end

  describe "#update?" do
    it "allows the product owner" do
      expect(described_class.new(owner, product).update?).to be(true)
    end

    it "denies another vendor" do
      expect(described_class.new(other_vendor, product).update?).to be(false)
    end

    it "denies customers" do
      expect(described_class.new(customer, product).update?).to be(false)
    end
  end

  describe "#destroy?" do
    it "allows owners to delete draft products" do
      expect(described_class.new(owner, product).destroy?).to be(true)
    end

    it "denies deletion of active products" do
      product.update!(status: :active)

      expect(described_class.new(owner, product).destroy?).to be(false)
    end
  end

  describe "#deactivate?" do
    it "allows admins" do
      expect(described_class.new(admin, product).deactivate?).to be(true)
    end

    it "denies customers" do
      expect(described_class.new(customer, product).deactivate?).to be(false)
    end
  end
end
