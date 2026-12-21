# frozen_string_literal: true

require "rails_helper"

RSpec.describe Checkout::PreviewService do
  let(:customer) { create(:user, role: :customer) }
  let(:vendor)   { create(:vendor_profile, :approved) }
  let(:category) { create(:category) }

  let(:product) do
    p = create(:product, :active,
               vendor_profile: vendor,
               category: category,
               price: "500.00")
    p.inventory.update!(quantity: 10)
    p
  end

  let(:shipping_address) { create(:address, user: customer, default_shipping: true) }
  let(:billing_address)  { create(:address, user: customer, default_billing: true) }

  def call_service(shipping_id: shipping_address.id, billing_id: billing_address.id)
    described_class.call(
      customer: customer,
      shipping_address_id: shipping_id,
      billing_address_id: billing_id
    )
  end

  def add_to_cart(qty = 1)
    cart = customer.cart || customer.create_cart!
    cart.cart_items.create!(product: product, quantity: qty)
  end

  describe ".call" do
    context "with a valid cart and addresses" do
      before { add_to_cart(2) }

      it "returns a successful result" do
        result = call_service
        expect(result).to be_success
      end

      it "calculates subtotal from backend prices (not cart prices)" do
        result = call_service
        expect(result.preview[:subtotal]).to eq("1000.00")
      end

      it "calculates 18% GST on subtotal" do
        result = call_service
        expect(result.preview[:tax_amount]).to eq("180.00")
      end

      it "applies free shipping" do
        result = call_service
        expect(result.preview[:shipping_amount]).to eq("0.00")
      end

      it "totals subtotal + tax + shipping" do
        result = call_service
        expect(result.preview[:total_amount]).to eq("1180.00")
      end

      it "includes line items with snapshots" do
        result = call_service
        item = result.preview[:line_items].first

        expect(item[:product_name]).to eq(product.name)
        expect(item[:sku]).to eq(product.sku)
        expect(item[:quantity]).to eq(2)
        expect(item[:unit_price]).to eq("500.00")
        expect(item[:line_total]).to eq("1000.00")
      end

      it "includes address snapshots" do
        result = call_service
        expect(result.preview[:shipping_address][:city]).to eq(shipping_address.city)
        expect(result.preview[:billing_address][:city]).to eq(billing_address.city)
      end

      it "includes currency" do
        result = call_service
        expect(result.preview[:currency]).to eq("INR")
      end
    end

    context "with an empty cart" do
      it "returns errors" do
        result = call_service
        expect(result).not_to be_success
        expect(result.errors).to include("Your cart is empty")
      end
    end

    context "with an inactive product" do
      before do
        add_to_cart
        product.update!(status: :inactive)
      end

      it "returns an error for the inactive product" do
        result = call_service
        expect(result).not_to be_success
        expect(result.errors.first).to include("no longer available")
      end
    end

    context "with a product from an unapproved vendor" do
      let(:pending_vendor) { create(:vendor_profile) }
      let(:pending_product) do
        # bypass the approved_vendor validation using a direct insert
        p = build(:product, :active, vendor_profile: vendor, category: category)
        p.save(validate: false)
        p.inventory.update!(quantity: 5)
        p.update_columns(vendor_profile_id: pending_vendor.id)
        p
      end

      before do
        cart = customer.cart || customer.create_cart!
        cart.cart_items.create!(product: pending_product, quantity: 1)
      end

      it "returns an error" do
        result = call_service
        expect(result).not_to be_success
        expect(result.errors.first).to include("vendor that is no longer active")
      end
    end

    context "with a product in an inactive category" do
      before do
        add_to_cart
        category.update!(active: false)
      end

      it "returns an error" do
        result = call_service
        expect(result).not_to be_success
        expect(result.errors.first).to include("inactive category")
      end
    end

    context "with insufficient stock" do
      before { add_to_cart(20) }

      it "returns an error with available quantity" do
        result = call_service
        expect(result).not_to be_success
        expect(result.errors.first).to include("Only 10 unit(s)")
      end
    end

    context "with an invalid shipping address" do
      before { add_to_cart }

      it "returns an error when shipping address id is wrong" do
        result = call_service(shipping_id: 999_999)
        expect(result).not_to be_success
        expect(result.errors).to include("Shipping address not found")
      end
    end

    context "with an invalid billing address" do
      before { add_to_cart }

      it "returns an error when billing address id is wrong" do
        result = call_service(billing_id: 999_999)
        expect(result).not_to be_success
        expect(result.errors).to include("Billing address not found")
      end
    end

    context "when address belongs to another customer" do
      let(:other_address) { create(:address) }

      before { add_to_cart }

      it "returns an error" do
        result = call_service(shipping_id: other_address.id)
        expect(result).not_to be_success
        expect(result.errors).to include("Shipping address not found")
      end
    end
  end
end
