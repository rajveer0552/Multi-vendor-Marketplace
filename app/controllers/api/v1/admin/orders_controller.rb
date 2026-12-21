# frozen_string_literal: true

module Api
  module V1
    module Admin
      class OrdersController < BaseController
        before_action :require_authenticated_user!

        # GET /api/v1/admin/orders
        def index
          authorize Order, :admin_index?

          orders = Order.includes(:order_items, :vendor_orders, :customer)
                        .recent
                        .limit(100)

          orders = apply_filters(orders)

          render json: {
            orders: orders.map { |o| OrderSerializer.new(o).as_json }
          }, status: :ok
        end

        # GET /api/v1/admin/orders/:id
        def show
          order = Order.includes(:order_items, :vendor_orders,
                                 :order_status_histories, :customer).find(params[:id])
          authorize order, :admin_show?

          render json: { order: OrderSerializer.new(order).as_json }, status: :ok
        end

        private

        def apply_filters(scope)
          scope = scope.where(order_status: params[:order_status]) if params[:order_status].present?
          scope = scope.where(payment_status: params[:payment_status]) if params[:payment_status].present?
          scope = scope.where(customer_id: params[:customer_id]) if params[:customer_id].present?
          scope
        end
      end
    end
  end
end
