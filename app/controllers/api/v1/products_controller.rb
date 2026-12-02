# frozen_string_literal: true

module Api
  module V1
    class ProductsController < BaseController
      before_action :require_authenticated_user!
      before_action :disable_caching
      before_action :set_product, only: %i[show update destroy]

      after_action :verify_authorized
      after_action :verify_policy_scoped, only: :index

      def index
        authorize Product

        pagination = Pagination.new(
          product_scope.order(created_at: :desc, id: :desc),
          page: params[:page]
        )

        render json: {
          products: pagination.records.map { |product| serialize(product) },
          pagination: pagination.metadata
        }
      end

      def show
        authorize @product

        render json: { product: serialize(@product) }
      end

      def create
        authorize Product

        product = current_user.vendor_profile.products.new

        ::Products::Save.new(
          product: product,
          attributes: product_params
        ).call

        render json: {
          message: "Product created successfully",
          product: serialize(product)
        }, status: :created
      end

      def update
        authorize @product

        ::Products::Save.new(
          product: @product,
          attributes: product_params
        ).call

        render json: {
          message: "Product updated successfully",
          product: serialize(@product)
        }
      end

      def destroy
        authorize @product

        ::Products::Destroy.new(
          product: @product
        ).call

        render json: {
          message: "Product deleted successfully"
        }
      end

      private

      def product_scope
        policy_scope(Product)
          .includes(:category, :vendor_profile)
          .with_attached_images
      end

      def set_product
        @product = Product.find(params[:id])
      end

      def product_params
        params.require(:product).permit(
          :name,
          :sku,
          :description,
          :price,
          :category_id,
          :status
        )
      end

      def serialize(product)
        ProductSerializer.new(product).as_json
      end

      def disable_caching
        response.headers["Cache-Control"] = "no-store"
      end
    end
  end
end
