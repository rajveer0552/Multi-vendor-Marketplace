# frozen_string_literal: true

class CartItemSerializer
  def initialize(item)
    @item = item
  end

  def as_json(*)
    {
      id: @item.id,
      quantity: @item.quantity,
      unit_price: @item.unit_price.to_s("F"),
      subtotal: @item.subtotal.to_s("F"),
      available: @item.available?,
      available_quantity: @item.available_quantity,
      availability_error: @item.availability_error,
      product: product_details
    }
  end

  private

  def product_details
    product = @item.product

    {
      id: product.id,
      name: product.name,
      sku: product.sku,
      currency: product.currency,
      store_name: product.vendor_profile.store_name,
      image_url: image_url(product)
    }
  end

  def image_url(product)
    image = product.images.first

    return unless image

    Rails.application.routes.url_helpers.rails_blob_path(
      image,
      only_path: true
    )
  end
end
