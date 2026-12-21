# frozen_string_literal: true

module Payments
  # Creates a Payment record for an order and returns the data needed
  # for the frontend to initiate payment with the provider.
  #
  # Day 15 creates the Payment record and returns a placeholder client_secret.
  # Day 16 (Stripe integration) will replace the provider call with the real
  # Stripe PaymentIntent API.
  #
  # Usage:
  #   result = Payments::CreateIntent.call(order: order, idempotency_key: key)
  #   result.payment        # Payment record
  #   result.client_secret  # Sent to frontend for payment UI
  #   result.errors         # Array of error strings
  class CreateIntent
    Result = Data.define(:payment, :client_secret, :errors) do
      def success?
        errors.empty?
      end
    end

    def self.call(order:, idempotency_key: nil)
      new(order: order, idempotency_key: idempotency_key).call
    end

    def initialize(order:, idempotency_key:)
      @order           = order
      @idempotency_key = idempotency_key
    end

    def call
      return existing_result if idempotency_match?

      unless @order.pending_payment?
        return Result.new(
          payment: nil,
          client_secret: nil,
          errors: ["Order is not in a payable state (#{@order.order_status})"]
        )
      end

      payment = nil

      ActiveRecord::Base.transaction do
        payment = Payment.create!(
          order: @order,
          amount: @order.total_amount,
          currency: @order.currency,
          status: :pending,
          provider: "stripe",
          idempotency_key: @idempotency_key,
          provider_metadata: {}
        )

        # Update order payment status to processing
        @order.update!(payment_status: :payment_processing)
      end

      # Day 16 will call Stripe here and store provider_reference + real client_secret
      client_secret = "pi_placeholder_#{payment.id}_secret"

      payment.update!(provider_metadata: { client_secret_hint: "ready_for_stripe" })

      Result.new(payment: payment, client_secret: client_secret, errors: [])
    rescue ActiveRecord::RecordInvalid => e
      Result.new(payment: nil, client_secret: nil, errors: [e.message])
    end

    private

    def idempotency_match?
      @idempotency_key.present? && @order.payment&.idempotency_key == @idempotency_key
    end

    def existing_result
      payment = @order.payment
      Result.new(
        payment: payment,
        client_secret: "pi_placeholder_#{payment.id}_secret",
        errors: []
      )
    end
  end
end
