# frozen_string_literal: true

# Stripe is configured via Rails credentials.
# Set keys with: bin/rails credentials:edit
#
# Expected structure in credentials.yml.enc:
#   stripe:
#     secret_key: sk_test_...
#     publishable_key: pk_test_...
#     webhook_secret: whsec_...
#
# In development, keys can also be provided via environment variables:
#   STRIPE_SECRET_KEY, STRIPE_PUBLISHABLE_KEY, STRIPE_WEBHOOK_SECRET
#
# NEVER commit real Stripe keys to source control.

stripe_secret = Rails.application.credentials.dig(:stripe, :secret_key) ||
                ENV.fetch("STRIPE_SECRET_KEY", nil)

if stripe_secret.present?
  Stripe.api_key = stripe_secret
  Stripe.api_version = "2024-06-20"
end
