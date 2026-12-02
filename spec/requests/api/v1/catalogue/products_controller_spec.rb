# frozen_string_literal: true

require "rails_helper"

RSpec.describe "Catalogue Products", type: :request do
  let!(:product) { create(:product, :active, name: "Cotton Shirt") }

  describe "GET /api/v1/catalogue/products" do
    it "allows unauthenticated visitors" do
      get "/api/v1/catalogue/products"

      expect(response).to have_http_status(:ok)
    end

    it "returns public products" do
      get "/api/v1/catalogue/products"

      expect(response.parsed_body["products"].pluck("id"))
        .to contain_exactly(product.id)
    end

    it "excludes draft products" do
      create(:product, status: :draft)

      get "/api/v1/catalogue/products"

      expect(response.parsed_body["products"].pluck("id"))
        .to contain_exactly(product.id)
    end

    it "returns pagination metadata" do
      get "/api/v1/catalogue/products"

      expect(response.parsed_body["pagination"]["total_count"]).to eq(1)
    end

    it "supports search" do
      get "/api/v1/catalogue/products", params: { search: "shirt" }

      expect(response.parsed_body["products"].pluck("id"))
        .to contain_exactly(product.id)
    end

    it "returns an empty result for unmatched searches" do
      get "/api/v1/catalogue/products", params: { search: "unknown" }

      expect(response.parsed_body["products"]).to be_empty
    end

    it "returns an empty result for pages beyond the last page" do
      get "/api/v1/catalogue/products", params: { page: 2 }

      expect(response.parsed_body["products"]).to be_empty
    end
  end

  describe "GET /api/v1/catalogue/products/:id" do
    it "returns public product details" do
      get "/api/v1/catalogue/products/#{product.id}"

      expect(response).to have_http_status(:ok)
      expect(response.parsed_body["product"]["name"]).to eq("Cotton Shirt")
    end

    it "returns not found for draft products" do
      draft = create(:product, status: :draft)

      get "/api/v1/catalogue/products/#{draft.id}"

      expect(response).to have_http_status(:not_found)
    end

    it "returns not found for inactive products" do
      product.update!(status: :inactive)

      get "/api/v1/catalogue/products/#{product.id}"

      expect(response).to have_http_status(:not_found)
    end

    it "returns not found for inactive categories" do
      product.category.update!(active: false)

      get "/api/v1/catalogue/products/#{product.id}"

      expect(response).to have_http_status(:not_found)
    end

    it "returns not found for missing products" do
      get "/api/v1/catalogue/products/999999999"

      expect(response).to have_http_status(:not_found)
    end

    it "returns stock availability" do
      product.inventory.update!(quantity: 5)

      get "/api/v1/catalogue/products/#{product.id}"

      expect(response.parsed_body["product"]["availability"]).to eq("low_stock")
    end

    it "does not expose internal stock quantities" do
      get "/api/v1/catalogue/products/#{product.id}"

      expect(response.parsed_body["product"])
        .not_to have_key("reserved_quantity")
    end

    it "does not expose private vendor information" do
      get "/api/v1/catalogue/products/#{product.id}"

      expect(response.parsed_body["product"]["vendor"].keys)
        .to contain_exactly("id", "store_name")
    end
  end
end
