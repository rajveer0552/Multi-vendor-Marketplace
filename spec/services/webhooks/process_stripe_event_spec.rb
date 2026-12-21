# frozen_string_literal: true

require "rails_helper"

RSpec.describe Webhooks::ProcessStripeEvent do
  let(:customer)       { create(:user, role: :customer) }
  let(:vendor_profile) { create(:vendor_profile, :approved) }
  let(:product) do
    p = create(:product, :active, vendor_profile: vendor_profile, price: "500.00")
    p.inventory.update!(quantity: 10)
    p
  end

  let(:order) do
    create(:order, customer: customer,
                   order_status: :pending_payment,
                   payment_status: :payment_processing)
  end

  let(:payment) do
    create(:payment,
           order: order,
           amount: "590.00",
           status: :processing,
           provider_reference: "pi_test_abc123")
  end

  def build_event(type, payment_intent_id: "pi_test_abc123", status: "succeeded", extra: {})
    intent_data = {
      "id" => payment_intent_id,
      "object" => "payment_intent",
      "status" => status,
      "amount" => 59_000,
      "amount_received" => 59_000,
      "currency" => "inr",
      "last_payment_error" => nil,
      "cancellation_reason" => nil
    }.merge(extra)

    Stripe::Event.construct_from(
      "id" => "evt_test_#{SecureRandom.hex(4)}",
      "type" => type,
      "data" => { "object" => intent_data }
    )
  end

  describe ".call — payment_intent.succeeded" do
    before { payment }

    it "marks the payment as succeeded" do
      described_class.call(event: build_event("payment_intent.succeeded"))

      expect(payment.reload.status).to eq("succeeded")
    end

    it "confirms the order" do
      described_class.call(event: build_event("payment_intent.succeeded"))

      expect(order.reload.order_status).to eq("confirmed")
      expect(order.reload.payment_status).to eq("payment_succeeded")
    end

    it "records a StripeEvent for idempotency" do
      event = build_event("payment_intent.succeeded")

      expect { described_class.call(event: event) }
        .to change(StripeEvent, :count).by(1)

      expect(StripeEvent.last.status).to eq("processed")
    end

    it "is idempotent — does not process the same event twice" do
      event = build_event("payment_intent.succeeded")

      described_class.call(event: event)
      expect { described_class.call(event: event) }
        .not_to(change { payment.reload.attributes })
    end

    it "records a PaymentAttempt" do
      described_class.call(event: build_event("payment_intent.succeeded"))

      expect(payment.payment_attempts.count).to eq(1)
      expect(payment.payment_attempts.last.status).to eq("succeeded")
    end
  end

  describe ".call — payment_intent.payment_failed" do
    before { payment }

    it "marks the payment as failed" do
      described_class.call(event: build_event(
        "payment_intent.payment_failed",
        status: "requires_payment_method",
        extra: {
          "last_payment_error" => {
            "code" => "card_declined",
            "message" => "Your card was declined."
          }
        }
      ))

      expect(payment.reload.status).to eq("failed")
    end

    it "sets order payment_status to payment_failed" do
      described_class.call(event: build_event(
        "payment_intent.payment_failed",
        status: "requires_payment_method"
      ))

      expect(order.reload.payment_status).to eq("payment_failed")
    end
  end

  describe ".call — payment_intent.canceled" do
    let(:order_item) do
      order.order_items.create!(
        product: product,
        vendor_profile: vendor_profile,
        product_name: product.name,
        sku: product.sku,
        unit_price: "500.00",
        quantity: 2,
        line_total: "1000.00",
        currency: "INR"
      )
    end

    before do
      product.inventory.update!(reserved_quantity: 2)
      InventoryReservation.create!(
        inventory: product.inventory,
        order_item: order_item,
        quantity: 2,
        status: :reserved,
        expires_at: 15.minutes.from_now
      )
      payment
    end

    it "releases inventory reservation" do
      described_class.call(event: build_event(
        "payment_intent.canceled",
        status: "canceled"
      ))

      expect(product.inventory.reload.reserved_quantity).to eq(0)
    end
  end

  describe ".call — unknown event type" do
    it "marks the event as ignored" do
      event = build_event("customer.created")
      described_class.call(event: event)

      expect(StripeEvent.last.status).to eq("ignored")
    end
  end

  describe ".call — no matching payment" do
    it "does not raise when payment_intent is not found" do
      expect do
        described_class.call(event: build_event(
          "payment_intent.succeeded",
          payment_intent_id: "pi_nonexistent"
        ))
      end.not_to raise_error
    end
  end
end
