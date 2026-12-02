# frozen_string_literal: true

require "rails_helper"

RSpec.describe VendorProfile, type: :model do
  subject(:vendor_profile) { build(:vendor_profile) }

  describe "associations" do
    it { is_expected.to belong_to(:user) }
    it { is_expected.to belong_to(:reviewed_by).optional }
  end

  describe "validations" do
    it { is_expected.to validate_presence_of(:business_name) }
    it { is_expected.to validate_presence_of(:store_name) }
    it { is_expected.to validate_presence_of(:description) }
    it { is_expected.to validate_presence_of(:business_email) }
    it { is_expected.to validate_presence_of(:phone_number) }
    it { is_expected.to validate_presence_of(:address) }
    it { is_expected.to validate_presence_of(:city) }
    it { is_expected.to validate_presence_of(:state) }
    it { is_expected.to validate_presence_of(:country) }
    it { is_expected.to validate_presence_of(:postal_code) }

    it { is_expected.to validate_length_of(:store_name).is_at_most(100) }
    it { is_expected.to validate_length_of(:description).is_at_most(2000) }

    it "is valid with valid attributes" do
      expect(vendor_profile).to be_valid
    end

    it "rejects invalid business emails" do
      vendor_profile.business_email = "invalid-email"

      expect(vendor_profile).not_to be_valid
    end

    it "rejects invalid phone numbers" do
      vendor_profile.phone_number = "invalid-phone"

      expect(vendor_profile).not_to be_valid
    end

    it "prevents duplicate applications for a user" do
      existing = create(:vendor_profile)
      duplicate = build(:vendor_profile, user: existing.user)

      expect(duplicate).not_to be_valid
    end

    it "prevents duplicate store names regardless of case" do
      existing = create(:vendor_profile)
      duplicate = build(:vendor_profile, store_name: existing.store_name.upcase)

      expect(duplicate).not_to be_valid
    end

    it "requires a rejection reason for rejected applications" do
      profile = build(:vendor_profile, :rejected, rejection_reason: nil)

      expect(profile).not_to be_valid
    end

    it "requires an admin reviewer" do
      profile = build(:vendor_profile, :approved, reviewed_by: build(:user))

      expect(profile).not_to be_valid
    end
  end

  describe "status" do
    it "defaults to pending" do
      expect(described_class.new).to be_pending
    end

    it "supports approved applications" do
      expect(build(:vendor_profile, :approved)).to be_approved
    end

    it "supports rejected applications" do
      expect(build(:vendor_profile, :rejected)).to be_rejected
    end

    it "rejects an invalid status" do
      vendor_profile.status = :unknown

      expect(vendor_profile).not_to be_valid
    end
  end
end
