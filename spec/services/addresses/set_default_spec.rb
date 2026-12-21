# frozen_string_literal: true

require "rails_helper"

RSpec.describe Addresses::SetDefault do
  let(:user) { create(:user, role: :customer) }

  describe ".call" do
    context "when setting default shipping" do
      it "marks the address as default_shipping" do
        address = create(:address, user: user)

        described_class.call(address: address, type: :shipping)

        expect(address.reload.default_shipping).to be(true)
      end

      it "clears the previous default_shipping address" do
        old_default = create(:address, user: user, default_shipping: true)
        new_address = create(:address, user: user)

        described_class.call(address: new_address, type: :shipping)

        expect(old_default.reload.default_shipping).to be(false)
        expect(new_address.reload.default_shipping).to be(true)
      end

      it "does not affect the default_billing flag" do
        billing_default = create(:address, user: user, default_billing: true)
        shipping_address = create(:address, user: user)

        described_class.call(address: shipping_address, type: :shipping)

        expect(billing_default.reload.default_billing).to be(true)
      end

      it "is idempotent when the address is already the default" do
        address = create(:address, user: user, default_shipping: true)

        expect { described_class.call(address: address, type: :shipping) }
          .not_to raise_error

        expect(address.reload.default_shipping).to be(true)
      end
    end

    context "when setting default billing" do
      it "marks the address as default_billing" do
        address = create(:address, user: user)

        described_class.call(address: address, type: :billing)

        expect(address.reload.default_billing).to be(true)
      end

      it "clears the previous default_billing address" do
        old_default = create(:address, user: user, default_billing: true)
        new_address = create(:address, user: user)

        described_class.call(address: new_address, type: :billing)

        expect(old_default.reload.default_billing).to be(false)
        expect(new_address.reload.default_billing).to be(true)
      end

      it "does not affect the default_shipping flag" do
        shipping_default = create(:address, user: user, default_shipping: true)
        billing_address  = create(:address, user: user)

        described_class.call(address: billing_address, type: :billing)

        expect(shipping_default.reload.default_shipping).to be(true)
      end
    end

    context "with an invalid type" do
      it "raises ArgumentError" do
        address = create(:address, user: user)

        expect do
          described_class.call(address: address, type: :unknown)
        end.to raise_error(ArgumentError, /type must be one of/)
      end
    end
  end
end
