# frozen_string_literal: true

require "rails_helper"

RSpec.describe Products::CatalogueQuery do
  let!(:shirt) do
    create(
      :product,
      :active,
      name: "Cotton Shirt",
      sku: "SHIRT-001",
      price: 500
    )
  end

  let!(:jeans) do
    create(
      :product,
      :active,
      name: "Blue Jeans",
      sku: "JEANS-001",
      price: 1500
    )
  end

  def catalogue(filters = {})
    described_class.new(filters).call
  end

  describe "visibility" do
    it "returns active products" do
      expect(catalogue).to contain_exactly(shirt, jeans)
    end

    it "excludes draft products" do
      create(:product, status: :draft)

      expect(catalogue).to contain_exactly(shirt, jeans)
    end

    it "excludes inactive products" do
      create(:product, status: :inactive)

      expect(catalogue).to contain_exactly(shirt, jeans)
    end

    it "excludes products in inactive categories" do
      shirt.category.update!(active: false)

      expect(catalogue).not_to include(shirt)
    end

    it "excludes products from unapproved vendors" do
      shirt.vendor_profile.update!(
        status: :rejected,
        rejection_reason: "Vendor no longer meets marketplace requirements"
      )
      expect(described_class.new.call).not_to include(shirt)
    end
  end

  describe "search" do
    it "searches by product name" do
      expect(catalogue(search: "shirt")).to contain_exactly(shirt)
    end

    it "searches without case sensitivity" do
      expect(catalogue(search: "COTTON")).to contain_exactly(shirt)
    end

    it "searches by SKU" do
      expect(catalogue(search: "JEANS-001")).to contain_exactly(jeans)
    end

    it "searches by description" do
      shirt.update!(description: "Comfortable summer clothing")

      expect(catalogue(search: "summer")).to contain_exactly(shirt)
    end

    it "returns no products for unmatched searches" do
      expect(catalogue(search: "nonexistent")).to be_empty
    end

    it "treats SQL wildcards as literal characters" do
      expect(catalogue(search: "%")).to be_empty
    end

    it "handles SQL injection strings safely" do
      expect(catalogue(search: "' OR 1=1 --")).to be_empty
    end
  end

  describe "filters" do
    it "filters by category" do
      expect(catalogue(category_id: shirt.category_id))
        .to contain_exactly(shirt)
    end

    it "filters by vendor" do
      expect(catalogue(vendor_id: shirt.vendor_profile_id))
        .to contain_exactly(shirt)
    end

    it "filters by minimum price" do
      expect(catalogue(min_price: 1000)).to contain_exactly(jeans)
    end

    it "filters by maximum price" do
      expect(catalogue(max_price: 1000)).to contain_exactly(shirt)
    end

    it "filters by a price range" do
      expect(catalogue(min_price: 400, max_price: 600))
        .to contain_exactly(shirt)
    end

    it "handles invalid prices" do
      expect(catalogue(min_price: "invalid")).to be_empty
    end

    it "handles invalid category IDs" do
      expect(catalogue(category_id: "invalid")).to be_empty
    end

    it "filters available products" do
      shirt.inventory.update!(quantity: 10)

      expect(catalogue(availability: "in_stock"))
        .to contain_exactly(shirt)
    end

    it "excludes products with fully reserved stock" do
      shirt.inventory.update!(quantity: 10, reserved_quantity: 10)

      expect(catalogue(availability: "in_stock")).to be_empty
    end

    it "combines search and price filters" do
      expect(catalogue(search: "shirt", max_price: 1000))
        .to contain_exactly(shirt)
    end
  end

  describe "sorting" do
    it "sorts by ascending price" do
      expect(catalogue(sort: "price_asc").to_a).to eq([shirt, jeans])
    end

    it "sorts by descending price" do
      expect(catalogue(sort: "price_desc").to_a).to eq([jeans, shirt])
    end

    it "sorts by ascending name" do
      expect(catalogue(sort: "name_asc").to_a).to eq([jeans, shirt])
    end

    it "sorts by descending name" do
      expect(catalogue(sort: "name_desc").to_a).to eq([shirt, jeans])
    end

    it "sorts newest products first" do
      expect(catalogue(sort: "newest").to_a).to eq([jeans, shirt])
    end

    it "uses default sorting for invalid options" do
      expect(catalogue(sort: "invalid").to_a).to eq([jeans, shirt])
    end
  end
end
