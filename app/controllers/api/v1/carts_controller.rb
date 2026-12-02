# frozen_string_literal: true

module Api
  module V1
    class CartsController < BaseController
      before_action :require_authenticated_user!
      before_action :require_customer!
      before_action :disable_caching
      before_action :set_cart

      after_action :verify_authorized

      def show
        authorize @cart

        render json: {
          cart: CartSerializer.new(@cart).as_json
        }
      end

      def clear
        authorize @cart, :clear?

        ::Carts::Mutation.new(cart: @cart).clear

        render json: {
          message: "Cart cleared successfully",
          cart: CartSerializer.new(@cart.reload).as_json
        }
      end

      private

      def set_cart
        @cart = ::Carts::FindOrCreate.new(
          user: current_user
        ).call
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
