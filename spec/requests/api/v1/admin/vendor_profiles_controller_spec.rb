# frozen_string_literal: true

require "rails_helper"

RSpec.describe Api::V1::Admin::VendorProfilesController, type: :request do
  let(:path) { "/api/v1/admin/vendor_profiles" }
  let(:profile) { create(:vendor_profile) }

  context "when authenticated as an admin" do
    let(:admin) { create(:user, :admin) }

    before { login_as_user(admin) }

    it "lists vendor applications" do
      profile

      get path, as: :json

      expect(response).to have_http_status(:ok)
      expect(response.parsed_body["vendor_profiles"].pluck("id")).to include(profile.id)
    end

    it "filters applications by status" do
      profile
      create(:vendor_profile, :rejected)

      get path, params: { status: "pending" }, as: :json

      expect(response.parsed_body["vendor_profiles"].pluck("status")).to eq(["pending"])
    end

    it "returns pagination information" do
      profile

      get path, as: :json

      expect(response.parsed_body.dig("pagination", "total_count")).to eq(1)
    end

    it "returns application details" do
      get "#{path}/#{profile.id}", as: :json

      expect(response).to have_http_status(:ok)
      expect(response.parsed_body.dig("vendor_profile", "id")).to eq(profile.id)
    end

    it "approves a vendor application" do
      patch "#{path}/#{profile.id}/approve", as: :json

      expect(response).to have_http_status(:ok)
      expect(profile.reload).to be_approved
      expect(profile.user.reload).to be_vendor
    end

    it "rejects a vendor application" do
      patch "#{path}/#{profile.id}/reject",
            params: { rejection_reason: "Invalid business details" },
            as: :json

      expect(response).to have_http_status(:ok)
      expect(profile.reload).to be_rejected
      expect(profile.user.reload).to be_customer
    end

    it "requires a rejection reason" do
      patch "#{path}/#{profile.id}/reject", as: :json

      expect(response).to have_http_status(422)
      expect(profile.reload).to be_pending
    end

    it "prevents repeated approval" do
      patch "#{path}/#{profile.id}/approve", as: :json
      patch "#{path}/#{profile.id}/approve", as: :json

      expect(response).to have_http_status(422)
    end

    it "returns not found for missing applications" do
      get "#{path}/0", as: :json

      expect(response).to have_http_status(:not_found)
    end

    it "rejects invalid status filters" do
      get path, params: { status: "invalid" }, as: :json

      expect(response).to have_http_status(422)
    end
  end

  context "when authenticated as a customer" do
    let(:user) { create(:user) }

    before { login_as_user(user) }

    it "denies listing applications" do
      get path, as: :json

      expect(response).to have_http_status(:forbidden)
    end

    it "denies viewing another application" do
      get "#{path}/#{profile.id}", as: :json

      expect(response).to have_http_status(:forbidden)
    end

    it "denies approving applications" do
      patch "#{path}/#{profile.id}/approve", as: :json

      expect(response).to have_http_status(:forbidden)
      expect(profile.reload).to be_pending
    end

    it "denies rejecting applications" do
      patch "#{path}/#{profile.id}/reject",
            params: { rejection_reason: "Rejected" },
            as: :json

      expect(response).to have_http_status(:forbidden)
    end
  end

  context "when unauthenticated" do
    it "denies listing applications" do
      get path, as: :json

      expect(response).to have_http_status(:unauthorized)
    end

    it "denies approval" do
      patch "#{path}/#{profile.id}/approve", as: :json

      expect(response).to have_http_status(:unauthorized)
    end
  end
end
