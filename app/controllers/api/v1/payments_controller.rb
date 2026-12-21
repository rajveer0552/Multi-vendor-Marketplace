# frozen_string_literal: true

module Api
  module V1
    class PaymentsController < BaseController
      before_action :require_authenticated_user!, except: :config

      # GET /api/v1/payments/config
      # Returns the Stripe publishable key for the frontend.
      # Publishable key is safe to expose — it only allows client-side operations.
      def config
        render json: {
          publishable_key: StripeConfig.publishable_key,
          provider: "stripe"
        }, status: :ok
      end

      # GET /api/v1/orders/:order_id/payment
      def show
        order = Order.includes(:payment).find(params[:order_id])
        authorize order, :show_payment?

        if order.payment
          render json: { payment: PaymentSerializer.new(order.payment).as_json }, status: :ok
        else
          render json: { error: "No payment found for this order" }, status: :not_found
        end
      end

      # POST /api/v1/orders/:order_id/payment
      # Creates a Stripe PaymentIntent and returns the client_secret.
      def create
        order = Order.find(params[:order_id])
        authorize order, :create_payment?

        result = Payments::CreateIntent.call(
          order: order,
          idempotency_key: params[:idempotency_key]
        )

        if result.success?
          render json: {
            payment: PaymentSerializer.new(result.payment).as_json,
            client_secret: result.client_secret
          }, status: :created
        else
          render json: { errors: result.errors }, status: :unprocessable_content
        end
      end
    end
  end
end
