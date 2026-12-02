# frozen_string_literal: true

require "rails_helper"

RSpec.describe CartPolicy do
  let(:customer) { create(:user, role: :customer) }
  let(:cart) { create(:cart, user: customer) }

  context "when the customer owns the cart" do
    subject(:policy) { described_class.new(customer, cart) }

    it { is_expected.to be_show }
    it { is_expected.to be_update }
    it { is_expected.to be_clear }
  end

  context "when the customer does not own the cart" do
    subject(:policy) do
      described_class.new(create(:user, role: :customer), cart)
    end

    it { is_expected.not_to be_show }
    it { is_expected.not_to be_update }
    it { is_expected.not_to be_clear }
  end

  context "when the user is an admin" do
    subject(:policy) do
      described_class.new(create(:user, role: :admin), cart)
    end

    it { is_expected.not_to be_show }
    it { is_expected.not_to be_update }
    it { is_expected.not_to be_clear }
  end

  context "when the user is a guest" do
    subject(:policy) { described_class.new(nil, cart) }

    it { is_expected.not_to be_show }
    it { is_expected.not_to be_update }
    it { is_expected.not_to be_clear }
  end
end
