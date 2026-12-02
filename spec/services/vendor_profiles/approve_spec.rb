# frozen_string_literal: true

require "rails_helper"

RSpec.describe VendorProfiles::Approve do
  subject(:service) do
    described_class.new(vendor_profile: profile, admin: admin)
  end

  let(:profile) { create(:vendor_profile) }
  let(:admin) { create(:user, :admin) }

  it "approves the application" do
    service.call

    expect(profile.reload).to be_approved
  end

  it "changes the applicant role to vendor" do
    service.call

    expect(profile.user.reload).to be_vendor
  end

  it "records the reviewing admin" do
    service.call

    expect(profile.reload.reviewed_by).to eq(admin)
  end

  it "records the review timestamp" do
    timestamp = Time.zone.parse("2026-11-27 12:00:00")

    travel_to(timestamp) do
      service.call

      expect(profile.reload.reviewed_at).to eq(timestamp)
    end
  end

  it "prevents repeated approval" do
    service.call

    expect { service.call }.to raise_error(
      VendorProfiles::ApplicationError,
      "Only pending applications can be approved"
    )
  end

  it "prevents approval of rejected applications" do
    rejected = create(:vendor_profile, :rejected)

    approval = described_class.new(vendor_profile: rejected, admin: admin)

    expect { approval.call }.to raise_error(VendorProfiles::ApplicationError)
  end

  it "rolls back approval if updating the user fails" do
    user = profile.user

    allow(user).to receive(:update!).and_raise(ActiveRecord::RecordInvalid.new(user))

    expect { service.call }.to raise_error(ActiveRecord::RecordInvalid)
    expect(profile.reload).to be_pending
    expect(user.reload).to be_customer
  end

  context "when the reviewer is not an admin" do
    let(:admin) { create(:user) }

    it "rejects the approval" do
      expect { service.call }.to raise_error(VendorProfiles::ApplicationError)
    end
  end
end
