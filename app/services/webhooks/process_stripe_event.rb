# frozen_string_literal: true

module Webhooks
  # Processes a verified Stripe webhook event.
  # Idempotent — returns early if the event has already been processed.
  # Each event type is handled in a separate private method.
  class ProcessStripeEvent
    HANDLED_EVENTS = %w[
      payment_intent.succeeded
      payment_intent.payment_failed
      payment_intent.canceled
    ].freeze

    def self.call(event:)
      new(event: event).call
    end

    def initialize(event:)
      @event = event
    end

    def call
      stripe_event = find_or_create_event_record
      return if stripe_event.processed? || stripe_event.ignored?

      unless HANDLED_EVENTS.include?(@event.type)
        stripe_event.update!(status: :ignored)
        return
      end

      ActiveRecord::Base.transaction do
        dispatch_event!
        stripe_event.update!(status: :processed)
      end
    rescue StandardError => e
      find_or_create_event_record.update!(
        status: :failed,
        error_message: e.message
      )
      raise
    end

    private

    def find_or_create_event_record
      StripeEvent.find_or_create_by!(stripe_event_id: @event.id) do |rec|
        rec.event_type = @event.type
        rec.payload    = safe_payload
        rec.status     = :pending
      end
    end

    def dispatch_event!
      case @event.type
      when "payment_intent.succeeded"
        handle_payment_succeeded!
      when "payment_intent.payment_failed"
        handle_payment_failed!
      when "payment_intent.canceled"
        handle_payment_canceled!
      end
    end

    def payment_intent
      @payment_intent ||= @event.data.object
    end

    def find_payment
      Payment.includes(order: %i[order_items vendor_orders]).find_by(
        provider_reference: payment_intent.id
      )
    end

    def handle_payment_succeeded!
      payment = find_payment
      return unless payment
      return if payment.succeeded? # idempotent

      Payments::RecordOutcome.call(
        payment: payment,
        outcome: "succeeded",
        provider_reference: payment_intent.id,
        metadata: {
          "stripe_status" => payment_intent.status,
          "amount_received" => payment_intent.amount_received
        }
      )
    end

    def handle_payment_failed!
      payment = find_payment
      return unless payment
      return if payment.failed?

      last_error = payment_intent.last_payment_error

      Payments::RecordOutcome.call(
        payment: payment,
        outcome: "failed",
        provider_reference: payment_intent.id,
        failure_code: last_error&.code,
        failure_message: last_error&.message,
        metadata: { "stripe_status" => payment_intent.status }
      )
    end

    def handle_payment_canceled!
      payment = find_payment
      return unless payment
      return if payment.cancelled?

      Payments::RecordOutcome.call(
        payment: payment,
        outcome: "cancelled",
        provider_reference: payment_intent.id,
        metadata: {
          "stripe_status" => payment_intent.status,
          "cancellation_reason" => payment_intent.cancellation_reason
        }
      )
    end

    # Strip sensitive fields before storing the payload snapshot.
    def safe_payload
      {
        "id" => @event.id,
        "type" => @event.type,
        "created" => @event.created,
        "object_id" => payment_intent.id,
        "amount" => payment_intent.amount,
        "currency" => payment_intent.currency,
        "status" => payment_intent.status
      }
    rescue StandardError
      { "id" => @event.id, "type" => @event.type }
    end
  end
end
