# frozen_string_literal: true

module Api
  module V1
    class OrdersController < BaseController
      before_action :require_authenticated_user!

      # POST /api/v1/orders/checkout_preview
      #
      # Validates the customer's cart against shipping and billing addresses,
      # calculates backend prices, and returns a preview payload.
      # Does NOT create any records.
      def checkout_preview
        authorize Order, :checkout_preview?

        result = Checkout::PreviewService.call(
          customer: current_user,
          shipping_address_id: checkout_params[:shipping_address_id],
          billing_address_id: checkout_params[:billing_address_id]
        )

        if result.success?
          render json: { preview: result.preview }, status: :ok
        else
          render json: { errors: result.errors }, status: :unprocessable_content
        end
      end

      # GET /api/v1/orders
      #
      # Returns the authenticated customer's own orders.
      def index
        authorize Order, :index?

        orders = policy_scope(Order)
                 .includes(:order_items)
                 .recent
                 .limit(50)

        render json: {
          orders: orders.map { |o| OrderSerializer.new(o).as_json }
        }, status: :ok
      end

      # GET /api/v1/orders/:id
      def show
        order = Order.includes(:order_items).find(params[:id])

        authorize order, :show?

        render json: { order: OrderSerializer.new(order).as_json },
               status: :ok
      end

      # POST /api/v1/orders
      def create
        authorize Order, :create?

        result = Checkout::PlaceOrder.call(
          customer: current_user,
          shipping_address_id: checkout_params[:shipping_address_id],
          billing_address_id: checkout_params[:billing_address_id],
          idempotency_key: checkout_params[:idempotency_key]
        )

        if result.success?
          render json: { order: OrderSerializer.new(result.order).as_json },
                 status: :created
        else
          render json: { errors: result.errors }, status: :unprocessable_content
        end
      end

      # POST /api/v1/orders/:id/cancel
      def cancel
        order = Order.includes(:order_items, :vendor_orders).find(params[:id])
        authorize order, :cancel?

        result = Orders::Transition.call(
          order: order,
          to_status: "cancelled",
          actor: current_user,
          event: "customer_cancelled",
          note: params[:note]
        )

        if result.success?
          render json: { order: OrderSerializer.new(result.order).as_json }, status: :ok
        else
          render json: { errors: result.errors }, status: :unprocessable_content
        end
      end

      private

      def checkout_params
        params.require(:checkout).permit(:shipping_address_id, :billing_address_id, :idempotency_key)
      end
    end
  end
end
