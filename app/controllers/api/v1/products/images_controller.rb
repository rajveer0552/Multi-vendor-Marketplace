# frozen_string_literal: true

module Api
  module V1
    module Products
      class ImagesController < BaseController
        before_action :require_authenticated_user!
        before_action :set_product

        after_action :verify_authorized

        def create
          authorize @product, :update?

          @product.with_lock do
            @product.images = @product.images.blobs + uploaded_images
            @product.save!
          end

          render_product("Images uploaded successfully", :created)
        end

        def destroy
          authorize @product, :update?

          @product.with_lock do
            image = @product.images.find(params[:id])
            image.purge_later
          end

          render_product("Image deleted successfully", :ok)
        end

        private

        def uploaded_images
          files = Array(params.require(:images))

          raise ActionController::ParameterMissing, :images unless files.all?(ActionDispatch::Http::UploadedFile)

          files
        end

        def set_product
          @product = Product.find(params[:product_id])
          response.headers["Cache-Control"] = "no-store"
        end

        def render_product(message, status)
          render json: {
            message: message,
            product: ProductSerializer.new(@product.reload).as_json
          }, status: status
        end
      end
    end
  end
end
