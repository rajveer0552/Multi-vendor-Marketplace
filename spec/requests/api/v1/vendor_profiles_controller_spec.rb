# frozen_string_literal: true

require "rails_helper"

RSpec.describe Api::V1::VendorProfilesController, type: :request do
  let(:path) { "/api/v1/vendor_profile" }
  let(:user) { create(:user) }
  let(:attributes) { attributes_for(:vendor_profile).except(:status) }

  context "when authenticated as a customer" do
    before { login_as_user(user) }

    it "returns no application for a new customer" do
      get path, as: :json

      expect(response).to have_http_status(:ok)
      expect(response.parsed_body["vendor_profile"]).to be_nil
    end

    it "creates a vendor application" do
      expect do
        post path, params: { vendor_profile: attributes }, as: :json
      end.to change(VendorProfile, :count).by(1)

      expect(response).to have_http_status(:created)
    end

    it "returns the application with pending status" do
      post path, params: { vendor_profile: attributes }, as: :json

      expect(response.parsed_body.dig("vendor_profile", "status")).to eq("pending")
    end

    it "returns the customer's existing application" do
      profile = create(:vendor_profile, user: user)

      get path, as: :json

      expect(response.parsed_body.dig("vendor_profile", "id")).to eq(profile.id)
    end

    it "prevents duplicate applications" do
      create(:vendor_profile, user: user)

      post path, params: { vendor_profile: attributes }, as: :json

      expect(response).to have_http_status(422)
    end

    it "ignores unauthorized status and user attributes" do
      payload = attributes.merge(status: "approved", user_id: create(:user).id)

      post path, params: { vendor_profile: payload }, as: :json

      expect(response).to have_http_status(:created)
      expect(user.reload.vendor_profile).to be_pending
      expect(user).to be_customer
    end

    it "rejects invalid application details" do
      post path,
           params: { vendor_profile: attributes.merge(store_name: "") },
           as: :json

      expect(response).to have_http_status(422)
    end

    it "allows rejected applications to be resubmitted" do
      profile = create(:vendor_profile, :rejected, user: user)

      post path, params: { vendor_profile: attributes }, as: :json

      expect(response).to have_http_status(:created)
      expect(profile.reload).to be_pending
    end
  end

  context "when authenticated as a vendor" do
    let(:user) { create(:user, :vendor) }

    before { login_as_user(user) }

    it "prevents submitting a new application" do
      post path, params: { vendor_profile: attributes }, as: :json

      expect(response).to have_http_status(:forbidden)
    end
  end

  context "when unauthenticated" do
    it "denies application access" do
      get path, as: :json

      expect(response).to have_http_status(:unauthorized)
    end

    it "denies application submission" do
      post path, params: { vendor_profile: attributes }, as: :json

      expect(response).to have_http_status(:unauthorized)
    end
  end
end
