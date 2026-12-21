# frozen_string_literal: true

module Api
  module V1
    module Webhooks
      class StripeController < ApplicationController
        # Stripe webhooks do not send CSRF tokens — skip protection.
        # Security is provided by webhook signature verification instead.
        protect_from_forgery with: :null_session

        # Must read raw body BEFORE Rails parses it.
        # Once parsed, the body bytes change and signature verification fails.
        before_action :verify_stripe_signature!

        # POST /api/v1/webhooks/stripe
        def create
          ::Webhooks::ProcessStripeEvent.call(event: @stripe_event)
          head :ok
        rescue ActiveRecord::RecordNotUnique
          head :ok
        rescue StandardError => e
          Rails.logger.error("[StripeWebhook] Processing error: #{e.class} — #{e.message}")
          head :unprocessable_content
        end

        private

        def verify_stripe_signature!
          payload    = request.body.read
          sig_header = request.env["HTTP_STRIPE_SIGNATURE"]
          secret     = StripeConfig.webhook_secret

          if secret.blank?
            Rails.logger.warn("[StripeWebhook] No webhook secret configured — rejecting request")
            head :bad_request and return
          end

          @stripe_event = Stripe::Webhook.construct_event(payload, sig_header, secret)
        rescue JSON::ParserError => e
          Rails.logger.warn("[StripeWebhook] Invalid JSON: #{e.message}")
          head :bad_request and return
        rescue Stripe::SignatureVerificationError => e
          Rails.logger.warn("[StripeWebhook] Signature verification failed: #{e.message}")
          head :bad_request and return
        end
      end
    end
  end
end
