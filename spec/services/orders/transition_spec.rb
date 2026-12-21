# frozen_string_literal: true

require "rails_helper"

RSpec.describe Orders::Transition do
  let(:customer) { create(:user, role: :customer) }
  let(:order)    { create(:order, customer: customer, order_status: :pending_payment) }

  describe ".call" do
    context "with a valid transition" do
      it "transitions the order status" do
        result = described_class.call(order: order, to_status: "confirmed")

        expect(result).to be_success
        expect(order.reload.order_status).to eq("confirmed")
      end

      it "records status history" do
        expect do
          described_class.call(order: order, to_status: "confirmed", actor: customer)
        end.to change(OrderStatusHistory, :count).by(1)

        history = OrderStatusHistory.last
        expect(history.from_status).to eq("pending_payment")
        expect(history.to_status).to eq("confirmed")
        expect(history.actor).to eq(customer)
      end
    end

    context "with an invalid transition" do
      it "returns errors without changing status" do
        result = described_class.call(order: order, to_status: "delivered")

        expect(result).not_to be_success
        expect(result.errors).to include(/Cannot transition/)
        expect(order.reload.order_status).to eq("pending_payment")
      end
    end

    context "when transitioning to cancelled" do
      let(:vendor)  { create(:vendor_profile, :approved) }
      let(:product) { create(:product, :active, vendor_profile: vendor).tap { |p| p.inventory.update!(quantity: 10) } }

      before do
        item = order.order_items.create!(
          product: product,
          vendor_profile: vendor,
          product_name: product.name,
          sku: product.sku,
          unit_price: "500.00",
          quantity: 2,
          line_total: "1000.00",
          currency: "INR"
        )
        product.inventory.update!(reserved_quantity: 2)
        InventoryReservation.create!(
          inventory: product.inventory,
          order_item: item,
          quantity: 2,
          status: :reserved,
          expires_at: 15.minutes.from_now
        )
        order.vendor_orders.create!(
          vendor_profile: vendor,
          subtotal: "1000.00",
          commission_rate: "0.10",
          commission_amount: "100.00",
          vendor_earnings: "900.00",
          currency: "INR",
          fulfilment_status: :pending
        )
      end

      it "releases inventory reservations" do
        described_class.call(order: order, to_status: "cancelled")

        expect(product.inventory.reload.reserved_quantity).to eq(0)
      end

      it "cancels vendor orders" do
        described_class.call(order: order, to_status: "cancelled")

        expect(order.vendor_orders.first.reload.fulfilment_status).to eq("cancelled")
      end
    end

    context "when transitioning terminal states" do
      it "cannot transition from cancelled" do
        order.update!(order_status: :cancelled)
        result = described_class.call(order: order, to_status: "confirmed")
        expect(result).not_to be_success
      end

      it "cannot transition from delivered" do
        order.update!(order_status: :delivered)
        result = described_class.call(order: order, to_status: "confirmed")
        expect(result).not_to be_success
      end
    end
  end
end
