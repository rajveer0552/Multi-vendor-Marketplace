# frozen_string_literal: true

class ProductSerializer
  ATTRIBUTES = %i[
    id
    vendor_profile_id
    category_id
    name
    sku
    description
    currency
    status
    created_at
    updated_at
  ].freeze

  def initialize(product)
    @product = product
  end

  def as_json(*)
    @product.as_json(only: ATTRIBUTES).merge(
      price: @product.price.to_s("F"),
      category: category_details,
      vendor: vendor_details,
      images: image_details
    )
  end

  private

  def category_details
    @product.category.as_json(only: %i[id name active])
  end

  def vendor_details
    @product.vendor_profile.as_json(only: %i[id store_name])
  end

  def image_details
    @product.images.map do |image|
      {
        id: image.id,
        filename: image.filename.to_s,
        url: Rails.application.routes.url_helpers.rails_blob_path(
          image,
          only_path: true
        )
      }
    end
  end
end
