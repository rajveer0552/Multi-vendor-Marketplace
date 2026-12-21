# frozen_string_literal: true

module Payments
  # Records the outcome of a payment attempt and triggers order state transitions.
  # Called by webhook handlers (Day 17) or manually during testing.
  # Idempotent — no-op if payment is already in a terminal state.
  class RecordOutcome
    Result = Data.define(:payment, :errors) do
      def success?
        errors.empty?
      end
    end

    def self.call(payment:, outcome:, provider_reference: nil, failure_code: nil, failure_message: nil, metadata: {})
      new(payment:, outcome:, options: {
            provider_reference:,
            failure_code:,
            failure_message:,
            metadata:
          }).call
    end

    def initialize(payment:, outcome:, options:)
      @payment            = payment
      @outcome            = outcome.to_s
      @provider_reference = options[:provider_reference]
      @failure_code       = options[:failure_code]
      @failure_message    = options[:failure_message]
      @metadata           = options[:metadata] || {}
    end

    def call
      # Idempotent — skip if already in terminal state
      return Result.new(payment: @payment, errors: []) if terminal?

      ActiveRecord::Base.transaction do
        record_attempt!
        update_payment!
        transition_order!
      end

      Result.new(payment: @payment.reload, errors: [])
    rescue ActiveRecord::RecordInvalid => e
      Result.new(payment: @payment, errors: [e.message])
    end

    private

    def terminal?
      %w[succeeded failed cancelled].include?(@payment.status)
    end

    def record_attempt!
      @payment.payment_attempts.create!(
        amount: @payment.amount,
        currency: @payment.currency,
        status: attempt_status,
        provider_reference: @provider_reference,
        failure_code: @failure_code,
        failure_message: @failure_message,
        provider_metadata: @metadata,
        attempted_at: Time.current
      )
    end

    def attempt_status
      @outcome == "succeeded" ? :succeeded : :failed
    end

    def update_payment!
      attrs = { status: payment_status }
      attrs[:provider_reference] = @provider_reference if @provider_reference.present?
      attrs[:succeeded_at] = Time.current if @outcome == "succeeded"
      attrs[:failed_at]    = Time.current if @outcome == "failed"
      @payment.update!(attrs)
    end

    def payment_status
      case @outcome
      when "succeeded" then :succeeded
      when "failed"    then :failed
      else :cancelled
      end
    end

    def transition_order!
      order = @payment.order

      case @outcome
      when "succeeded"
        order.update!(payment_status: :payment_succeeded)
        Orders::Transition.call(
          order: order,
          to_status: "confirmed",
          event: "payment_confirmed",
          note: "Payment succeeded via #{order.payment&.provider}"
        )
        InventoryReservations::Consume.call(
          order_items: order.order_items.includes(:inventory_reservation)
        )
      when "cancelled"
        order.update!(payment_status: :payment_failed)
        Orders::Transition.call(
          order: order,
          to_status: "cancelled",
          event: "payment_cancelled",
          note: "Payment cancelled"
        )
      else
        order.update!(payment_status: :payment_failed)
      end
    end
  end
end
