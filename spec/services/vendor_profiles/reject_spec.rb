# frozen_string_literal: true

require "rails_helper"

RSpec.describe VendorProfiles::Reject do
  subject(:service) do
    described_class.new(
      vendor_profile: profile,
      admin: admin,
      reason: reason
    )
  end

  let(:profile) { create(:vendor_profile) }
  let(:admin) { create(:user, :admin) }
  let(:reason) { "Business details are incomplete" }

  it "rejects the application" do
    service.call

    expect(profile.reload).to be_rejected
  end

  it "preserves the customer role" do
    service.call

    expect(profile.user.reload).to be_customer
  end

  it "records the rejection reason" do
    service.call

    expect(profile.reload.rejection_reason).to eq(reason)
  end

  it "records the reviewing admin" do
    service.call

    expect(profile.reload.reviewed_by).to eq(admin)
  end

  it "prevents repeated rejection" do
    service.call

    expect { service.call }.to raise_error(VendorProfiles::ApplicationError)
  end

  context "when the reason is blank" do
    let(:reason) { " " }

    it "rejects the operation" do
      expect { service.call }.to raise_error(
        VendorProfiles::ApplicationError,
        "Rejection reason is required"
      )
    end
  end

  context "when the reviewer is not an admin" do
    let(:admin) { create(:user) }

    it "rejects the operation" do
      expect { service.call }.to raise_error(VendorProfiles::ApplicationError)
    end
  end

  context "when the application is already approved" do
    let(:profile) { create(:vendor_profile, :approved) }

    it "prevents rejection" do
      expect { service.call }.to raise_error(VendorProfiles::ApplicationError)
    end
  end
end
