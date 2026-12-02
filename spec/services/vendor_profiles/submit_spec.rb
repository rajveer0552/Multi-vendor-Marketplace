# frozen_string_literal: true

require "rails_helper"

RSpec.describe VendorProfiles::Submit do
  subject(:service) do
    described_class.new(user: user, attributes: attributes)
  end

  let(:user) { create(:user) }
  let(:attributes) { attributes_for(:vendor_profile).except(:status) }

  it "creates a vendor profile" do
    expect { service.call }.to change(VendorProfile, :count).by(1)
  end

  it "creates a pending application" do
    expect(service.call).to be_pending
  end

  it "does not change the customer role" do
    service.call

    expect(user.reload).to be_customer
  end

  it "prevents duplicate pending applications" do
    create(:vendor_profile, user: user)

    expect { service.call }.to raise_error(
      VendorProfiles::ApplicationError,
      "A vendor application already exists"
    )
  end

  it "allows rejected applications to be resubmitted" do
    profile = create(:vendor_profile, :rejected, user: user)

    expect(service.call.id).to eq(profile.id)
    expect(profile.reload).to be_pending
    expect(profile.rejection_reason).to be_nil
  end

  it "clears previous review information when resubmitting" do
    profile = create(:vendor_profile, :rejected, user: user)

    service.call

    expect(profile.reload.reviewed_at).to be_nil
    expect(profile.reviewed_by).to be_nil
  end

  context "when the user is an admin" do
    let(:user) { create(:user, :admin) }

    it "rejects the application" do
      expect { service.call }.to raise_error(VendorProfiles::ApplicationError)
    end
  end

  context "when the user is a vendor" do
    let(:user) { create(:user, :vendor) }

    it "rejects the application" do
      expect { service.call }.to raise_error(VendorProfiles::ApplicationError)
    end
  end
end
