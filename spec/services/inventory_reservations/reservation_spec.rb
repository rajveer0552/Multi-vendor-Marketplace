# frozen_string_literal: true

# rubocop:disable RSpec/MultipleDescribes

require "rails_helper"

RSpec.describe InventoryReservations::Reserve do
  let(:customer) { create(:user, role: :customer) }
  let(:vendor)   { create(:vendor_profile, :approved) }
  let(:category) { create(:category) }
  let(:order)    { create(:order, customer: customer) }

  def make_product(qty)
    p = create(:product, :active, vendor_profile: vendor, category: category)
    p.inventory.update!(quantity: qty)
    p
  end

  def make_order_item(product, quantity)
    order.order_items.create!(
      product: product,
      vendor_profile: product.vendor_profile,
      product_name: product.name,
      sku: product.sku,
      unit_price: product.price,
      quantity: quantity,
      line_total: product.price * quantity,
      currency: "INR"
    )
  end

  describe ".call" do
    it "creates a reservation and increases reserved_quantity" do
      product = make_product(10)
      item    = make_order_item(product, 3)

      described_class.call(order_items: [item])

      expect(product.inventory.reload.reserved_quantity).to eq(3)
      expect(item.inventory_reservation.reload.status).to eq("reserved")
    end

    it "is idempotent — does not double-reserve" do
      product = make_product(10)
      item    = make_order_item(product, 3)

      described_class.call(order_items: [item])
      described_class.call(order_items: [item])

      expect(product.inventory.reload.reserved_quantity).to eq(3)
    end

    it "raises RecordInvalid when stock is insufficient" do
      product = make_product(1)
      item    = make_order_item(product, 5)

      expect do
        described_class.call(order_items: [item])
      end.to raise_error(ActiveRecord::RecordInvalid)
    end
  end
end

RSpec.describe InventoryReservations::Release do
  let(:customer) { create(:user, role: :customer) }
  let(:order)    { create(:order, customer: customer) }

  def make_reserved_item
    vendor   = create(:vendor_profile, :approved)
    product  = create(:product, :active, vendor_profile: vendor)
    product.inventory.update!(quantity: 10, reserved_quantity: 3)
    item = order.order_items.create!(
      product: product,
      vendor_profile: product.vendor_profile,
      product_name: product.name,
      sku: product.sku,
      unit_price: product.price,
      quantity: 3,
      line_total: product.price * 3,
      currency: "INR"
    )
    InventoryReservation.create!(
      inventory: product.inventory,
      order_item: item,
      quantity: 3,
      status: :reserved,
      expires_at: 15.minutes.from_now
    )
    item
  end

  describe ".call" do
    it "releases reservation and reduces reserved_quantity" do
      item = make_reserved_item
      inventory = item.product.inventory

      described_class.call(order_items: [item])

      expect(inventory.reload.reserved_quantity).to eq(0)
      expect(item.inventory_reservation.reload.status).to eq("released")
    end

    it "is idempotent — does not double-release" do
      item = make_reserved_item
      inventory = item.product.inventory

      described_class.call(order_items: [item])
      described_class.call(order_items: [item])

      expect(inventory.reload.reserved_quantity).to eq(0)
    end
  end
end

RSpec.describe InventoryReservations::Consume do
  let(:customer) { create(:user, role: :customer) }
  let(:order)    { create(:order, customer: customer) }

  def make_reserved_item
    vendor  = create(:vendor_profile, :approved)
    product = create(:product, :active, vendor_profile: vendor)
    product.inventory.update!(quantity: 10, reserved_quantity: 2)
    item = order.order_items.create!(
      product: product,
      vendor_profile: product.vendor_profile,
      product_name: product.name,
      sku: product.sku,
      unit_price: product.price,
      quantity: 2,
      line_total: product.price * 2,
      currency: "INR"
    )
    InventoryReservation.create!(
      inventory: product.inventory,
      order_item: item,
      quantity: 2,
      status: :reserved,
      expires_at: 15.minutes.from_now
    )
    item
  end

  describe ".call" do
    it "deducts stock and marks reservation as consumed" do
      item = make_reserved_item
      inventory = item.product.inventory

      described_class.call(order_items: [item])

      expect(inventory.reload.quantity).to eq(8)
      expect(inventory.reload.reserved_quantity).to eq(0)
      expect(item.inventory_reservation.reload.status).to eq("consumed")
    end

    it "is idempotent — does not double-consume" do
      item = make_reserved_item
      inventory = item.product.inventory

      described_class.call(order_items: [item])
      described_class.call(order_items: [item])

      expect(inventory.reload.quantity).to eq(8)
    end
  end
end

# rubocop:enable RSpec/MultipleDescribes
