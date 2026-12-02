# frozen_string_literal: true

require "rails_helper"

RSpec.describe "Catalogue Vendors", type: :request do
  let!(:product) { create(:product, :active) }

  it "allows unauthenticated visitors" do
    get "/api/v1/catalogue/vendors"

    expect(response).to have_http_status(:ok)
  end

  it "returns vendors with public products" do
    get "/api/v1/catalogue/vendors"

    expect(response.parsed_body["vendors"].pluck("id"))
      .to contain_exactly(product.vendor_profile_id)
  end

  it "excludes vendors without public products" do
    create(:vendor_profile, :approved)

    get "/api/v1/catalogue/vendors"

    expect(response.parsed_body["vendors"].pluck("id"))
      .to contain_exactly(product.vendor_profile_id)
  end

  it "excludes vendors with only draft products" do
    create(:product, status: :draft)

    get "/api/v1/catalogue/vendors"

    expect(response.parsed_body["vendors"].pluck("id"))
      .to contain_exactly(product.vendor_profile_id)
  end

  it "does not expose private vendor details" do
    get "/api/v1/catalogue/vendors"

    expect(response.parsed_body["vendors"].first.keys)
      .to contain_exactly("id", "store_name")
  end
end
