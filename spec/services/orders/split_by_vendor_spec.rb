# frozen_string_literal: true

require "rails_helper"

RSpec.describe Orders::SplitByVendor do
  let(:customer) { create(:user, role: :customer) }
  let(:order)    { create(:order, customer: customer) }

  def make_item(vendor_profile:, price: "500.00")
    product = create(:product, :active, vendor_profile: vendor_profile, price: price)
    product.inventory.update!(quantity: 10)
    order.order_items.create!(
      product: product,
      vendor_profile: vendor_profile,
      product_name: product.name,
      sku: product.sku,
      unit_price: price,
      quantity: 1,
      line_total: price,
      currency: "INR"
    )
  end

  describe ".call" do
    it "creates one VendorOrder per distinct vendor" do
      vendor_a = create(:vendor_profile, :approved)
      vendor_b = create(:vendor_profile, :approved)
      make_item(vendor_profile: vendor_a)
      make_item(vendor_profile: vendor_b)

      expect { described_class.call(order: order) }
        .to change(VendorOrder, :count).by(2)
    end

    it "groups items from the same vendor into one VendorOrder" do
      vendor = create(:vendor_profile, :approved)
      make_item(vendor_profile: vendor)
      make_item(vendor_profile: vendor)

      described_class.call(order: order)

      expect(VendorOrder.count).to eq(1)
      expect(VendorOrder.first.order_items.count).to eq(2)
    end

    it "calculates vendor subtotal correctly" do
      vendor = create(:vendor_profile, :approved)
      make_item(vendor_profile: vendor, price: "300.00")
      make_item(vendor_profile: vendor, price: "200.00")

      described_class.call(order: order)

      vo = VendorOrder.first
      expect(vo.subtotal).to eq(BigDecimal("500.00"))
    end

    it "calculates 10% commission" do
      vendor = create(:vendor_profile, :approved)
      make_item(vendor_profile: vendor, price: "1000.00")

      described_class.call(order: order)

      vo = VendorOrder.first
      expect(vo.commission_amount).to eq(BigDecimal("100.00"))
      expect(vo.vendor_earnings).to eq(BigDecimal("900.00"))
    end

    it "links order_items to their vendor_order" do
      vendor = create(:vendor_profile, :approved)
      item = make_item(vendor_profile: vendor)

      described_class.call(order: order)

      expect(item.reload.vendor_order).to be_present
    end
  end
end
