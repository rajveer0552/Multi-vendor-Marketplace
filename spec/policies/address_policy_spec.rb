# frozen_string_literal: true

require "rails_helper"

RSpec.describe AddressPolicy do
  let(:customer)       { create(:user, role: :customer) }
  let(:other_customer) { create(:user, role: :customer) }
  let(:vendor)         { create(:user, role: :vendor) }
  let(:admin)          { create(:user, role: :admin) }
  let(:address)        { create(:address, user: customer) }

  actions = %i[show? update? destroy? set_default_shipping? set_default_billing?]

  context "when the customer owns the address" do
    subject(:policy) { described_class.new(customer, address) }

    it { is_expected.to be_index }
    it { is_expected.to be_create }

    actions.each do |action|
      it { is_expected.to send(:"be_#{action.to_s.delete('?')}") }
    end
  end

  context "when the customer does not own the address" do
    subject(:policy) { described_class.new(other_customer, address) }

    it { is_expected.to be_index }
    it { is_expected.to be_create }

    actions.each do |action|
      it { is_expected.not_to send(:"be_#{action.to_s.delete('?')}") }
    end
  end

  context "when the user is a vendor" do
    subject(:policy) { described_class.new(vendor, address) }

    it { is_expected.not_to be_index }
    it { is_expected.not_to be_create }

    actions.each do |action|
      it { is_expected.not_to send(:"be_#{action.to_s.delete('?')}") }
    end
  end

  context "when the user is an admin" do
    subject(:policy) { described_class.new(admin, address) }

    it { is_expected.not_to be_index }
    it { is_expected.not_to be_create }

    actions.each do |action|
      it { is_expected.not_to send(:"be_#{action.to_s.delete('?')}") }
    end
  end

  context "when the user is a guest" do
    subject(:policy) { described_class.new(nil, address) }

    it { is_expected.not_to be_index }
    it { is_expected.not_to be_create }

    actions.each do |action|
      it { is_expected.not_to send(:"be_#{action.to_s.delete('?')}") }
    end
  end

  describe "Scope" do
    it "returns only the customer's own addresses" do
      own_address   = create(:address, user: customer)
      other_address = create(:address, user: other_customer)

      scope = described_class::Scope.new(customer, Address).resolve

      expect(scope).to include(own_address)
      expect(scope).not_to include(other_address)
    end

    it "returns no addresses for a vendor" do
      create(:address, user: customer)
      scope = described_class::Scope.new(vendor, Address).resolve

      expect(scope).to be_empty
    end

    it "returns no addresses for an admin" do
      create(:address, user: customer)
      scope = described_class::Scope.new(admin, Address).resolve

      expect(scope).to be_empty
    end

    it "returns no addresses for a guest" do
      create(:address, user: customer)
      scope = described_class::Scope.new(nil, Address).resolve

      expect(scope).to be_empty
    end
  end
end
