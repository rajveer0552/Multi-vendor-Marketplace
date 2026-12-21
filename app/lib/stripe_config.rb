# frozen_string_literal: true

module StripeConfig
  def self.publishable_key
    Rails.application.credentials.dig(:stripe, :publishable_key) ||
      ENV.fetch("STRIPE_PUBLISHABLE_KEY", nil)
  end

  def self.webhook_secret
    Rails.application.credentials.dig(:stripe, :webhook_secret) ||
      ENV.fetch("STRIPE_WEBHOOK_SECRET", nil)
  end

  def self.configured?
    Stripe.api_key.present?
  end
end
