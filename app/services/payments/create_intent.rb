# frozen_string_literal: true

module Payments
  # Creates a Stripe PaymentIntent for an order and persists a Payment record.
  # Idempotent via idempotency_key — returns the existing payment if the key
  # has already been used.
  #
  # The client_secret is returned to the frontend so it can mount
  # Stripe Payment Element to collect card details securely.
  #
  # Backend amounts are always used — the frontend never supplies the amount.
  # INR amounts are converted to integer paise (1 INR = 100 paise).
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
      nil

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

        @order.update!(payment_status: :payment_processing)
      end

      # Call Stripe outside the DB transaction to avoid holding the lock
      # while waiting for the network.
      client_secret = create_stripe_intent!(payment)

      Result.new(payment: payment.reload, client_secret: client_secret, errors: [])
    rescue Stripe::StripeError => e
      # Roll back the payment record on Stripe failure
      payment&.update(status: :failed)
      @order.update(payment_status: :payment_failed)
      Result.new(payment: nil, client_secret: nil, errors: [e.message])
    rescue ActiveRecord::RecordInvalid => e
      Result.new(payment: nil, client_secret: nil, errors: [e.message])
    end

    private

    def idempotency_match?
      @idempotency_key.present? && @order.payment&.idempotency_key == @idempotency_key
    end

    def existing_result
      payment = @order.payment
      # Return stored client_secret from metadata if available
      cs = payment.provider_metadata&.dig("client_secret") ||
           "pi_placeholder_#{payment.id}_secret"
      Result.new(payment: payment, client_secret: cs, errors: [])
    end

    def create_stripe_intent!(payment)
      if StripeConfig.configured?
        create_real_stripe_intent!(payment)
      else
        create_placeholder_intent!(payment)
      end
    end

    def create_real_stripe_intent!(payment)
      intent = Stripe::PaymentIntent.create(
        {
          amount: to_paise(@order.total_amount),
          currency: @order.currency.downcase,
          metadata: {
            order_id: @order.id,
            order_number: @order.order_number,
            payment_id: payment.id
          },
          description: "Order #{@order.order_number}"
        },
        { idempotency_key: "pi_#{payment.id}" }
      )

      payment.update!(
        provider_reference: intent.id,
        status: :processing,
        provider_metadata: {
          "client_secret" => intent.client_secret,
          "stripe_intent_id" => intent.id,
          "stripe_status" => intent.status
        }
      )

      intent.client_secret
    end

    def create_placeholder_intent!(payment)
      # Stripe not configured — used in test/development without real keys.
      # Day 17 webhooks handle the real confirmation flow.
      placeholder = "pi_placeholder_#{payment.id}_secret_#{SecureRandom.hex(8)}"

      payment.update!(
        status: :processing,
        provider_metadata: {
          "client_secret" => placeholder,
          "mode" => "placeholder"
        }
      )

      placeholder
    end

    # Stripe requires amounts in the smallest currency unit.
    # INR uses paise: 1 INR = 100 paise.
    def to_paise(amount)
      (BigDecimal(amount.to_s) * 100).to_i
    end
  end
end
