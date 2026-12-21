# frozen_string_literal: true

require "rails_helper"

RSpec.describe Address, type: :model do
  subject(:address) { build(:address) }

  describe "associations" do
    it { is_expected.to belong_to(:user) }
  end

  describe "validations" do
    it { is_expected.to validate_presence_of(:full_name) }
    it { is_expected.to validate_length_of(:full_name).is_at_most(100) }

    it { is_expected.to validate_presence_of(:phone) }
    it { is_expected.to validate_length_of(:phone).is_at_most(15) }

    it { is_expected.to validate_presence_of(:address_line_1) }
    it { is_expected.to validate_length_of(:address_line_1).is_at_most(255) }

    it { is_expected.to validate_length_of(:address_line_2).is_at_most(255) }

    it { is_expected.to validate_presence_of(:city) }
    it { is_expected.to validate_length_of(:city).is_at_most(100) }

    it { is_expected.to validate_presence_of(:state) }
    it { is_expected.to validate_length_of(:state).is_at_most(100) }

    it { is_expected.to validate_presence_of(:postal_code) }
    it { is_expected.to validate_presence_of(:country) }

    it "is valid with correct attributes" do
      expect(address).to be_valid
    end

    describe "phone format" do
      it "accepts a valid 10-digit mobile number" do
        address.phone = "9876543210"
        expect(address).to be_valid
      end

      it "accepts a number prefixed with +91" do
        address.phone = "+919876543210"
        expect(address).to be_valid
      end

      it "rejects a landline-style number" do
        address.phone = "0112345678"
        expect(address).not_to be_valid
      end

      it "rejects a number shorter than 10 digits" do
        address.phone = "987654"
        expect(address).not_to be_valid
      end

      it "rejects letters in phone" do
        address.phone = "98765ABCDE"
        expect(address).not_to be_valid
      end
    end

    describe "postal_code format" do
      it "accepts a valid 6-digit PIN" do
        address.postal_code = "400001"
        expect(address).to be_valid
      end

      it "rejects a 5-digit postal code" do
        address.postal_code = "40000"
        expect(address).not_to be_valid
      end

      it "rejects a 7-digit postal code" do
        address.postal_code = "4000011"
        expect(address).not_to be_valid
      end

      it "rejects letters in postal code" do
        address.postal_code = "40000A"
        expect(address).not_to be_valid
      end
    end

    describe "country validation" do
      it "accepts IN" do
        address.country = "IN"
        expect(address).to be_valid
      end

      it "rejects unsupported country codes" do
        address.country = "US"
        expect(address).not_to be_valid
      end
    end
  end

  describe "default address logic" do
    let(:user) { create(:user, role: :customer) }

    describe "#set_as_first_address_defaults!" do
      it "sets default_shipping and default_billing on the first address" do
        address = create(:address, user: user)
        address.set_as_first_address_defaults!

        expect(address.reload.default_shipping).to be(true)
        expect(address.reload.default_billing).to be(true)
      end

      it "does not change defaults if other addresses exist" do
        create(:address, user: user, default_shipping: true, default_billing: true)
        second = create(:address, user: user)

        expect { second.set_as_first_address_defaults! }
          .not_to(change { [second.reload.default_shipping, second.reload.default_billing] })
      end
    end

    describe "#promote_other_defaults!" do
      it "promotes the next address when the default is deleted" do
        first  = create(:address, user: user, default_shipping: true, default_billing: true)
        second = create(:address, user: user)

        first.promote_other_defaults!

        expect(second.reload.default_shipping).to be(true)
        expect(second.reload.default_billing).to be(true)
      end

      it "does not promote if no other address exists" do
        only_address = create(:address, user: user, default_shipping: true, default_billing: true)

        expect { only_address.promote_other_defaults! }.not_to raise_error
      end

      it "does not alter an address that is not a default" do
        non_default = create(:address, user: user)

        expect { non_default.promote_other_defaults! }
          .not_to(change { non_default.reload.slice(:default_shipping, :default_billing) })
      end
    end
  end

  describe "partial unique index for defaults" do
    let(:user) { create(:user, role: :customer) }

    it "prevents two default_shipping addresses for the same user" do
      create(:address, user: user, default_shipping: true)

      expect do
        create(:address, user: user, default_shipping: true)
      end.to raise_error(ActiveRecord::RecordNotUnique)
    end

    it "prevents two default_billing addresses for the same user" do
      create(:address, user: user, default_billing: true)

      expect do
        create(:address, user: user, default_billing: true)
      end.to raise_error(ActiveRecord::RecordNotUnique)
    end

    it "allows two non-default addresses for the same user" do
      create(:address, user: user)

      expect do
        create(:address, user: user)
      end.not_to raise_error
    end

    it "allows different users to each have a default_shipping address" do
      other_user = create(:user, role: :customer)

      create(:address, user: user,       default_shipping: true)
      create(:address, user: other_user, default_shipping: true)

      expect(described_class.where(default_shipping: true).count).to eq(2)
    end
  end
end
