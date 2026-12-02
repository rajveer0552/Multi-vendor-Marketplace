# frozen_string_literal: true

module Api
  module V1
    module Catalogue
      class ProductsController < BaseController
        before_action :disable_caching

        def index
          pagination = Pagination.new(
            catalogue_products,
            page: params[:page]
          )

          render json: {
            products: pagination.records.map do |product|
              serialize(product)
            end,
            pagination: pagination.metadata
          }
        end

        def show
          product = Product.publicly_visible
                           .includes(:category, :vendor_profile, :inventory)
                           .with_attached_images
                           .find(params[:id])

          render json: {
            product: serialize(product)
          }
        end

        private

        def catalogue_products
          ::Products::CatalogueQuery.new(filter_params).call
                                    .includes(:category, :vendor_profile, :inventory)
                                    .with_attached_images
        end

        def filter_params
          params.permit(
            :search,
            :category_id,
            :vendor_id,
            :min_price,
            :max_price,
            :availability,
            :sort
          )
        end

        def serialize(product)
          PublicProductSerializer.new(product).as_json
        end

        def disable_caching
          response.headers["Cache-Control"] = "no-store"
        end
      end
    end
  end
end
