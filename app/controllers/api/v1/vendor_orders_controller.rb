# frozen_string_literal: true

module Api
  module V1
    class VendorOrdersController < BaseController
      before_action :require_authenticated_user!

      # GET /api/v1/vendor_orders
      # Optional: ?fulfilment_status=pending|processing|shipped|delivered|cancelled
      def index
        authorize VendorOrder, :index?

        vendor_orders = policy_scope(VendorOrder)
                        .includes(:order, order_items: :product)
                        .recent

        if params[:fulfilment_status].present?
          vendor_orders = vendor_orders.where(fulfilment_status: params[:fulfilment_status])
        end

        render json: {
          vendor_orders: vendor_orders.map { |vo| VendorOrderSerializer.new(vo).as_json }
        }, status: :ok
      end

      # GET /api/v1/vendor_orders/:id
      def show
        vendor_order = VendorOrder.includes(
          :order,
          order_items: :product
        ).find(params[:id])
        authorize vendor_order, :show?

        render json: { vendor_order: VendorOrderSerializer.new(vendor_order, include_customer_shipping: true).as_json },
               status: :ok
      end

      # PATCH /api/v1/vendor_orders/:id/advance
      def advance
        vendor_order = VendorOrder.includes(:order).find(params[:id])
        authorize vendor_order, :advance?

        result = Orders::VendorFulfilment.call(
          vendor_order: vendor_order,
          to_status: params[:to_status],
          tracking_number: params[:tracking_number],
          carrier: params[:carrier],
          actor: current_user
        )

        if result.success?
          render json: { vendor_order: VendorOrderSerializer.new(result.vendor_order).as_json },
                 status: :ok
        else
          render json: { errors: result.errors }, status: :unprocessable_content
        end
      end
    end
  end
end
