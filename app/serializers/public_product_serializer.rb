# frozen_string_literal: true

class PublicProductSerializer
  ATTRIBUTES = %i[
    id
    name
    sku
    description
    currency
    created_at
  ].freeze

  def initialize(product)
    @product = product
  end

  def as_json(*)
    @product.as_json(only: ATTRIBUTES).merge(
      price: @product.price.to_s("F"),
      category: category_details,
      vendor: vendor_details,
      availability: availability,
      images: product_images
    )
  end

  private

  def category_details
    {
      id: @product.category.id,
      name: @product.category.name
    }
  end

  def vendor_details
    {
      id: @product.vendor_profile.id,
      store_name: @product.vendor_profile.store_name
    }
  end

  def availability
    inventory = @product.inventory

    return "out_of_stock" unless inventory

    inventory.stock_status
  end

  def product_images
    @product.images.map do |image|
      {
        id: image.id,
        url: Rails.application.routes.url_helpers.rails_blob_path(
          image,
          only_path: true
        )
      }
    end
  end
end
