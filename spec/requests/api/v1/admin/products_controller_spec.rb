# frozen_string_literal: true

require "rails_helper"

RSpec.describe "Api::V1::Admin::Products" do
  let(:product) { create(:product, :active) }

  describe "PATCH /api/v1/admin/products/:id/deactivate" do
    it "allows admins to deactivate products" do
      login_as_user(create(:user, :admin))

      patch "/api/v1/admin/products/#{product.id}/deactivate"

      expect(response).to have_http_status(:ok)
      expect(product.reload).to be_inactive
    end

    it "denies customers" do
      login_as_user(create(:user))

      patch "/api/v1/admin/products/#{product.id}/deactivate"

      expect(response).to have_http_status(:forbidden)
    end
  end
end
