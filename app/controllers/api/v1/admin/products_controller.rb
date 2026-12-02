# frozen_string_literal: true

module Api
  module V1
    module Admin
      class ProductsController < BaseController
        before_action :require_authenticated_user!

        after_action :verify_authorized

        def deactivate
          product = Product.find(params[:id])
          authorize product, :deactivate?

          product.with_lock do
            product.update!(status: :inactive)
          end

          response.headers["Cache-Control"] = "no-store"

          render json: {
            message: "Product deactivated successfully",
            product: ProductSerializer.new(product).as_json
          }
        end
      end
    end
  end
end
