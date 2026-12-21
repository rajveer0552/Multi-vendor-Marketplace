# frozen_string_literal: true

require "rails_helper"

RSpec.describe OrderPolicy do
  let(:customer)       { create(:user, role: :customer) }
  let(:other_customer) { create(:user, role: :customer) }
  let(:vendor)         { create(:user, role: :vendor) }
  let(:admin)          { create(:user, role: :admin) }
  let(:order)          { create(:order, customer: customer) }

  context "when the customer owns the order" do
    subject(:policy) { described_class.new(customer, order) }

    it { is_expected.to be_index }
    it { is_expected.to be_checkout_preview }
    it { is_expected.to be_show }
  end

  context "when a different customer" do
    subject(:policy) { described_class.new(other_customer, order) }

    it { is_expected.to be_index }
    it { is_expected.to be_checkout_preview }
    it { is_expected.not_to be_show }
  end

  context "when the user is a vendor" do
    subject(:policy) { described_class.new(vendor, order) }

    it { is_expected.not_to be_index }
    it { is_expected.not_to be_checkout_preview }
    it { is_expected.not_to be_show }
  end

  context "when the user is an admin" do
    subject(:policy) { described_class.new(admin, order) }

    it { is_expected.not_to be_index }
    it { is_expected.not_to be_checkout_preview }
    it { is_expected.not_to be_show }
  end

  context "when the user is a guest" do
    subject(:policy) { described_class.new(nil, order) }

    it { is_expected.not_to be_index }
    it { is_expected.not_to be_checkout_preview }
    it { is_expected.not_to be_show }
  end

  describe "Scope" do
    it "returns only the customer's own orders" do
      own_order   = create(:order, customer: customer)
      other_order = create(:order, customer: other_customer)

      scope = described_class::Scope.new(customer, Order).resolve

      expect(scope).to include(own_order)
      expect(scope).not_to include(other_order)
    end

    it "returns no orders for a vendor" do
      create(:order, customer: customer)
      scope = described_class::Scope.new(vendor, Order).resolve

      expect(scope).to be_empty
    end

    it "returns no orders for an admin" do
      create(:order, customer: customer)
      scope = described_class::Scope.new(admin, Order).resolve

      expect(scope).to be_empty
    end
  end
end
