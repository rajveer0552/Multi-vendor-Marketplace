# frozen_string_literal: true

require "rails_helper"

RSpec.describe "Webhooks::Stripe", type: :request do
  let(:webhook_secret) { "whsec_test_secret" }

  def stripe_event_object(event_type, event_id: nil, payment_intent_id: "pi_test_xyz")
    intent_data = Stripe::PaymentIntent.construct_from(
      "id" => payment_intent_id,
      "object" => "payment_intent",
      "status" => "succeeded",
      "amount" => 59_000,
      "amount_received" => 59_000,
      "currency" => "inr",
      "last_payment_error" => nil,
      "cancellation_reason" => nil
    )

    Stripe::Event.construct_from(
      "id" => event_id || "evt_test_#{SecureRandom.hex(4)}",
      "type" => event_type,
      "created" => Time.now.to_i,
      "data" => { "object" => intent_data }
    )
  end

  def post_webhook(event_type = "payment_intent.succeeded", valid: true, event_id: nil)
    event = stripe_event_object(event_type, event_id: event_id)

    if valid
      allow(Stripe::Webhook).to receive(:construct_event).and_return(event)
    else
      allow(Stripe::Webhook).to receive(:construct_event)
        .and_raise(Stripe::SignatureVerificationError.new("bad sig", "header"))
    end

    post "/api/v1/webhooks/stripe",
         params: { type: event_type }.to_json,
         headers: {
           "CONTENT_TYPE" => "application/json",
           "HTTP_STRIPE_SIGNATURE" => "t=#{Time.now.to_i},v1=test"
         }
  end

  before do
    allow(StripeConfig).to receive(:webhook_secret).and_return(webhook_secret)
  end

  describe "POST /api/v1/webhooks/stripe" do
    context "with a valid signature" do
      it "returns 200" do
        post_webhook
        expect(response).to have_http_status(:ok)
      end

      it "creates a StripeEvent record" do
        expect { post_webhook }.to change(StripeEvent, :count).by(1)
      end

      it "is idempotent for duplicate events" do
        fixed_id = "evt_test_duplicate_#{SecureRandom.hex(4)}"

        post_webhook("payment_intent.succeeded", event_id: fixed_id)
        post_webhook("payment_intent.succeeded", event_id: fixed_id)

        expect(StripeEvent.where(stripe_event_id: fixed_id).count).to eq(1)
        expect(response).to have_http_status(:ok)
      end

      it "marks the StripeEvent as processed" do
        post_webhook
        expect(StripeEvent.last.status).to eq("processed")
      end

      it "marks unknown events as ignored" do
        post_webhook("customer.created")
        expect(StripeEvent.last.status).to eq("ignored")
      end
    end

    context "with an invalid signature" do
      it "returns 400" do
        post_webhook(valid: false)
        expect(response).to have_http_status(:bad_request)
      end

      it "does not create a StripeEvent record" do
        expect { post_webhook(valid: false) }.not_to change(StripeEvent, :count)
      end
    end

    context "when webhook secret is not configured" do
      before { allow(StripeConfig).to receive(:webhook_secret).and_return(nil) }

      it "returns 400" do
        post "/api/v1/webhooks/stripe",
             params: "{}",
             headers: { "CONTENT_TYPE" => "application/json" }

        expect(response).to have_http_status(:bad_request)
      end
    end
  end
end
