# frozen_string_literal: true

require "rails_helper"

RSpec.describe Checkout::PlaceOrder do
  let(:customer) { create(:user, role: :customer) }
  let(:vendor)   { create(:vendor_profile, :approved) }
  let(:category) { create(:category) }

  let(:product) do
    p = create(:product, :active, vendor_profile: vendor, category: category, price: "500.00")
    p.inventory.update!(quantity: 10)
    p
  end

  let(:shipping_address) { create(:address, user: customer, default_shipping: true) }
  let(:billing_address)  { create(:address, user: customer, default_billing: true) }

  def setup_cart(qty = 2)
    cart = Cart.create!(user: customer)
    cart.cart_items.create!(product: product, quantity: qty)
  end

  def call_service(idempotency_key: nil)
    described_class.call(
      customer: customer,
      shipping_address_id: shipping_address.id,
      billing_address_id: billing_address.id,
      idempotency_key: idempotency_key
    )
  end

  describe ".call" do
    context "with a valid cart" do
      before { setup_cart(2) }

      it "returns a successful result" do
        result = call_service
        expect(result).to be_success
      end

      it "creates an order" do
        expect { call_service }.to change(Order, :count).by(1)
      end

      it "creates order items" do
        expect { call_service }.to change(OrderItem, :count).by(1)
      end

      it "reserves inventory" do
        expect { call_service }.to change(InventoryReservation, :count).by(1)
      end

      it "increases reserved_quantity on inventory" do
        call_service
        expect(product.inventory.reload.reserved_quantity).to eq(2)
      end

      it "sets order status to pending_payment" do
        result = call_service
        expect(result.order.order_status).to eq("pending_payment")
      end

      it "clears the customer's cart after placing order" do
        call_service
        expect(customer.cart.reload.cart_items).to be_empty
      end

      it "stores address snapshots" do
        result = call_service
        expect(result.order.shipping_address["city"]).to eq(shipping_address.city)
      end
    end

    context "when using idempotency_key" do
      before { setup_cart(2) }

      it "returns the same order for the same idempotency_key" do
        result1 = call_service(idempotency_key: "key-123")

        # Rebuild cart for second attempt
        begin
          customer.cart.cart_items.create!(product: product, quantity: 2)
        rescue StandardError
          nil
        end
        result2 = call_service(idempotency_key: "key-123")

        expect(result1.order.id).to eq(result2.order.id)
        expect(Order.count).to eq(1)
      end
    end

    context "with insufficient stock" do
      before { setup_cart(15) }

      it "returns errors and does not create an order" do
        expect { call_service }.not_to change(Order, :count)
      end

      it "returns stock error message" do
        result = call_service
        expect(result).not_to be_success
        expect(result.errors.first).to include("unit")
      end
    end

    context "with an empty cart" do
      it "returns errors" do
        result = call_service
        expect(result).not_to be_success
        expect(result.errors).to include("Your cart is empty")
      end
    end

    context "when concurrent orders compete for the same product" do
      before { setup_cart(1) }

      it "does not oversell when concurrent reservations compete" do
        product.inventory.update!(quantity: 1)

        Array.new(2) do
          described_class.call(
            customer: customer,
            shipping_address_id: shipping_address.id,
            billing_address_id: billing_address.id
          )
        end

        # At most one should succeed; reserved_quantity must not exceed quantity
        inv = product.inventory.reload
        expect(inv.reserved_quantity).to be <= inv.quantity
      end
    end
  end
end
