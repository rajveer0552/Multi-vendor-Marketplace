# frozen_string_literal: true

require "rails_helper"

RSpec.describe "Catalogue Categories", type: :request do
  let!(:category) { create(:category, active: true) }

  it "allows unauthenticated visitors" do
    get "/api/v1/catalogue/categories"

    expect(response).to have_http_status(:ok)
  end

  it "returns active categories only" do
    create(:category, active: false)

    get "/api/v1/catalogue/categories"

    expect(response.parsed_body["categories"].pluck("id"))
      .to contain_exactly(category.id)
  end

  it "returns categories ordered by name" do
    category.update!(name: "Zebra")
    first_category = create(:category, name: "Accessories")

    get "/api/v1/catalogue/categories"

    expect(response.parsed_body["categories"].pluck("id"))
      .to eq([first_category.id, category.id])
  end
end
