# frozen_string_literal: true

require "rails_helper"

RSpec.describe "Api::V1::Products::Images" do
  let(:product) { create(:product) }
  let(:vendor) { product.vendor_profile.user }

  let(:image) do
    fixture_file_upload(
      Rails.root.join("spec/fixtures/files/product.png"),
      "image/png"
    )
  end

  describe "POST /api/v1/products/:product_id/images" do
    it "allows the owner to upload an image" do
      login_as_user(vendor)

      post "/api/v1/products/#{product.id}/images",
           params: { images: [image] }

      expect(response).to have_http_status(:created)
      expect(product.reload.images.count).to eq(1)
    end

    it "denies uploads from another vendor" do
      other_vendor = create(:vendor_profile, :approved).user
      login_as_user(other_vendor)

      post "/api/v1/products/#{product.id}/images",
           params: { images: [image] }

      expect(response).to have_http_status(:forbidden)
    end

    it "rejects more than five images" do
      login_as_user(vendor)

      post "/api/v1/products/#{product.id}/images",
           params: { images: Array.new(6) { image } }

      expect(response.status).to eq(422)
    end
  end
end
