# frozen_string_literal: true

require "rails_helper"

RSpec.describe VendorOrderPolicy do
  let(:vendor_profile) { create(:vendor_profile, :approved) }
  let(:vendor)         { vendor_profile.user }
  let(:other_vendor)   { create(:vendor_profile, :approved).user }
  let(:customer)       { create(:user, role: :customer) }
  let(:admin)          { create(:user, role: :admin) }
  let(:order)          { create(:order, customer: customer) }
  let(:vendor_order)   { create(:vendor_order, order: order, vendor_profile: vendor_profile) }

  context "when the vendor owns the vendor order" do
    subject(:policy) { described_class.new(vendor, vendor_order) }

    it { is_expected.to be_index }
    it { is_expected.to be_show }
    it { is_expected.to be_advance }
  end

  context "when a different vendor" do
    subject(:policy) { described_class.new(other_vendor, vendor_order) }

    it { is_expected.to be_index }
    it { is_expected.not_to be_show }
    it { is_expected.not_to be_advance }
  end

  context "when admin" do
    subject(:policy) { described_class.new(admin, vendor_order) }

    it { is_expected.to be_index }
    it { is_expected.to be_show }
    it { is_expected.not_to be_advance }
  end

  context "when customer" do
    subject(:policy) { described_class.new(customer, vendor_order) }

    it { is_expected.not_to be_index }
    it { is_expected.not_to be_show }
    it { is_expected.not_to be_advance }
  end

  describe "Scope" do
    it "returns only the vendor's own vendor_orders" do
      own   = create(:vendor_order, vendor_profile: vendor_profile)
      other = create(:vendor_order, vendor_profile: create(:vendor_profile, :approved))

      scope = described_class::Scope.new(vendor, VendorOrder).resolve
      expect(scope).to include(own)
      expect(scope).not_to include(other)
    end

    it "returns all vendor_orders for admin" do
      create(:vendor_order, vendor_profile: vendor_profile)
      scope = described_class::Scope.new(admin, VendorOrder).resolve
      expect(scope.count).to eq(VendorOrder.count)
    end
  end
end
