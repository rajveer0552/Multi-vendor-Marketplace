# frozen_string_literal: true

module Api
  module V1
    class CartItemsController < BaseController
      before_action :require_authenticated_user!
      before_action :require_customer!
      before_action :disable_caching
      before_action :set_cart

      after_action :verify_authorized

      def create
        authorize @cart, :update?

        mutation.add(
          product_id: create_params[:product_id],
          quantity: create_params[:quantity]
        )

        render_cart("Product added to cart", :created)
      end

      def update
        authorize @cart, :update?

        mutation.update(
          item_id: params[:id],
          quantity: update_params[:quantity]
        )

        render_cart("Cart updated successfully")
      end

      def destroy
        authorize @cart, :update?

        mutation.remove(item_id: params[:id])

        render_cart("Product removed from cart")
      end

      private

      def set_cart
        @cart = ::Carts::FindOrCreate.new(
          user: current_user
        ).call
      end

      def mutation
        ::Carts::Mutation.new(cart: @cart)
      end

      def create_params
        params.require(:cart_item).permit(
          :product_id,
          :quantity
        )
      end

      def update_params
        params.require(:cart_item).permit(:quantity)
      end

      def render_cart(message, status = :ok)
        render json: {
          message: message,
          cart: CartSerializer.new(@cart.reload).as_json
        }, status: status
      end

      def require_customer!
        return if current_user.customer?

        raise Pundit::NotAuthorizedError
      end

      def disable_caching
        response.headers["Cache-Control"] = "no-store"
      end
    end
  end
end
