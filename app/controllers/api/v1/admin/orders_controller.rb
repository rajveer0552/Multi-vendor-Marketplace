# frozen_string_literal: true

module Api
  module V1
    module Admin
      class OrdersController < BaseController
        before_action :require_authenticated_user!

        # GET /api/v1/admin/orders
        # Filters: order_status, payment_status, customer_id, vendor_profile_id
        def index
          authorize Order, :admin_index?

          scope = Order.includes(:customer, :order_items, :vendor_orders)
                       .recent
                       .limit(100)

          scope = apply_filters(scope)

          render json: {
            orders: scope.map { |o| AdminOrderSerializer.new(o).as_json }
          }, status: :ok
        end

        # GET /api/v1/admin/orders/:id
        def show
          order = Order.includes(
            :customer, :order_items, :vendor_orders, :order_status_histories
          ).find(params[:id])

          authorize order, :admin_show?

          render json: { order: AdminOrderSerializer.new(order, full: true).as_json },
                 status: :ok
        end

        # PATCH /api/v1/admin/orders/:id/transition
        # Admin-only force transition — bypasses normal customer-facing restrictions
        def transition
          order = Order.includes(:order_items, :vendor_orders).find(params[:id])
          authorize order, :admin_transition?

          result = Orders::Transition.call(
            order: order,
            to_status: params[:to_status],
            actor: current_user,
            event: "admin_forced_transition",
            note: params[:note]
          )

          if result.success?
            render json: { order: AdminOrderSerializer.new(result.order).as_json },
                   status: :ok
          else
            render json: { errors: result.errors }, status: :unprocessable_content
          end
        end

        # PATCH /api/v1/admin/orders/:id/update_payment_status
        # Admin-only — only used for internal reconciliation, never to simulate payment
        def update_payment_status
          order = Order.find(params[:id])
          authorize order, :admin_update_payment_status?

          new_status = params[:payment_status]

          unless Order.payment_statuses.key?(new_status)
            return render json: { error: "Invalid payment status" }, status: :unprocessable_content
          end

          order.update!(payment_status: new_status)

          OrderStatusHistory.create!(
            order: order,
            actor: current_user,
            from_status: order.order_status,
            to_status: order.order_status,
            event: "admin_payment_status_update",
            note: "Payment status set to #{new_status} by admin"
          )

          render json: { order: AdminOrderSerializer.new(order).as_json }, status: :ok
        end

        private

        def apply_filters(scope)
          scope = scope.where(order_status: params[:order_status]) if params[:order_status].present?
          scope = scope.where(payment_status: params[:payment_status]) if params[:payment_status].present?
          scope = scope.where(customer_id: params[:customer_id]) if params[:customer_id].present?
          if params[:vendor_profile_id].present?
            scope = scope.joins(:vendor_orders)
                         .where(vendor_orders: { vendor_profile_id: params[:vendor_profile_id] })
                         .distinct
          end
          scope
        end
      end
    end
  end
end
