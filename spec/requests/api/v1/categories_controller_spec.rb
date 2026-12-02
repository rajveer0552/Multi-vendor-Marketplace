# frozen_string_literal: true

require "rails_helper"

RSpec.describe "Api::V1::Categories" do
  let(:customer) { create(:user) }
  let(:admin) { create(:user, :admin) }

  describe "GET /api/v1/categories" do
    it "rejects unauthenticated requests" do
      get "/api/v1/categories"

      expect(response).to have_http_status(:unauthorized)
    end

    it "returns active categories for customers" do
      active = create(:category)
      create(:category, :inactive)

      login_as_user(customer)
      get "/api/v1/categories"

      expect(response).to have_http_status(:ok)
      expect(response.parsed_body["categories"].pluck("id")).to eq([active.id])
    end

    it "returns all categories for admins" do
      create(:category)
      create(:category, :inactive)

      login_as_user(admin)
      get "/api/v1/categories"

      expect(response).to have_http_status(:ok)
      expect(response.parsed_body["categories"].size).to eq(2)
    end
  end
end
