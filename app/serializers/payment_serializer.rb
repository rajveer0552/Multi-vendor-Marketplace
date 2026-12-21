# frozen_string_literal: true

class PaymentSerializer
  def initialize(payment)
    @payment = payment
  end

  def as_json(*)
    {
      id: @payment.id,
      order_id: @payment.order_id,
      amount: @payment.amount.to_s("F"),
      currency: @payment.currency,
      status: @payment.status,
      provider: @payment.provider,
      # provider_reference exposed so frontend can confirm with Stripe
      provider_reference: @payment.provider_reference,
      succeeded_at: @payment.succeeded_at,
      failed_at: @payment.failed_at,
      created_at: @payment.created_at,
      attempt_count: @payment.payment_attempts.size
    }
  end
end
