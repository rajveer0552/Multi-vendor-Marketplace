# frozen_string_literal: true

require "rails_helper"

RSpec.describe "Api::V1::Products" do
  let(:vendor_profile) { create(:vendor_profile, :approved) }
  let(:vendor) { vendor_profile.user }
  let(:category) { create(:category) }
  let(:customer) { create(:user) }

  let(:attributes) do
    {
      name: "Cotton T-Shirt",
      sku: "TSHIRT-001",
      description: "Premium cotton T-shirt",
      price: "499.99",
      category_id: category.id,
      status: "draft"
    }
  end

  describe "POST /api/v1/products" do
    it "creates products for approved vendors" do
      login_as_user(vendor)

      post "/api/v1/products",
           params: { product: attributes },
           as: :json

      expect(response).to have_http_status(:created)
      expect(Product.last.vendor_profile).to eq(vendor_profile)
    end

    it "denies customers" do
      login_as_user(customer)

      post "/api/v1/products",
           params: { product: attributes },
           as: :json

      expect(response).to have_http_status(:forbidden)
    end

    it "ignores vendor ownership injection" do
      other_profile = create(:vendor_profile, :approved)
      login_as_user(vendor)

      post "/api/v1/products",
           params: { product: attributes.merge(vendor_profile_id: other_profile.id) },
           as: :json

      expect(response).to have_http_status(:created)
      expect(Product.last.vendor_profile).to eq(vendor_profile)
    end

    it "rejects invalid prices" do
      login_as_user(vendor)

      post "/api/v1/products",
           params: { product: attributes.merge(price: -100) },
           as: :json

      expect(response.status).to eq(422)
    end
  end

  describe "GET /api/v1/products" do
    it "returns only products owned by the vendor" do
      own_product = create(:product, vendor_profile: vendor_profile)
      create(:product)

      login_as_user(vendor)
      get "/api/v1/products"

      expect(response).to have_http_status(:ok)
      expect(response.parsed_body["products"].pluck("id")).to eq([own_product.id])
    end

    it "returns all products for admins" do
      create_list(:product, 2)
      login_as_user(create(:user, :admin))

      get "/api/v1/products"

      expect(response).to have_http_status(:ok)
      expect(response.parsed_body["products"].size).to eq(2)
    end
  end

  describe "PATCH /api/v1/products/:id" do
    it "allows vendors to update their products" do
      product = create(:product, vendor_profile: vendor_profile)
      login_as_user(vendor)

      patch "/api/v1/products/#{product.id}",
            params: { product: { price: "599.99" } },
            as: :json

      expect(response).to have_http_status(:ok)
      expect(product.reload.price).to eq(BigDecimal("599.99"))
    end

    it "denies updates to another vendor's products" do
      product = create(:product)
      login_as_user(vendor)

      patch "/api/v1/products/#{product.id}",
            params: { product: { name: "Unauthorized update" } },
            as: :json

      expect(response).to have_http_status(:forbidden)
    end
  end

  describe "DELETE /api/v1/products/:id" do
    it "allows vendors to delete their draft products" do
      product = create(:product, vendor_profile: vendor_profile)
      login_as_user(vendor)

      delete "/api/v1/products/#{product.id}"

      expect(response).to have_http_status(:ok)
      expect(Product.exists?(product.id)).to be(false)
    end

    it "denies deletion of active products" do
      product = create(:product, :active, vendor_profile: vendor_profile)
      login_as_user(vendor)

      delete "/api/v1/products/#{product.id}"

      expect(response).to have_http_status(:forbidden)
    end
  end
end
