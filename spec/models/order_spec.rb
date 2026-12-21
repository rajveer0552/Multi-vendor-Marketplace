# frozen_string_literal: true

require "rails_helper"

RSpec.describe Order, type: :model do
  subject(:order) { build(:order) }

  describe "associations" do
    it { is_expected.to belong_to(:customer).class_name("User") }
    it { is_expected.to have_many(:order_items).dependent(:destroy) }
  end

  describe "validations" do
    it { is_expected.to validate_presence_of(:shipping_address) }
    it { is_expected.to validate_presence_of(:billing_address) }

    it "enforces order_number uniqueness" do
      existing = create(:order)
      duplicate = build(:order, order_number: existing.order_number)
      expect(duplicate).not_to be_valid
      expect(duplicate.errors[:order_number]).to include("has already been taken")
    end

    it "is valid with correct attributes" do
      expect(order).to be_valid
    end

    describe "currency" do
      it "accepts INR" do
        order.currency = "INR"
        expect(order).to be_valid
      end

      it "rejects other currencies" do
        order.currency = "USD"
        expect(order).not_to be_valid
      end
    end

    describe "monetary amounts" do
      %i[subtotal shipping_amount tax_amount discount_amount total_amount].each do |field|
        it "rejects negative #{field}" do
          order.send(:"#{field}=", -1)
          expect(order).not_to be_valid
        end

        it "accepts zero #{field}" do
          order.send(:"#{field}=", 0)
          expect(order).to be_valid
        end
      end
    end

    describe "order_status enum" do
      described_class.order_statuses.each_key do |status|
        it "accepts #{status}" do
          order.order_status = status
          expect(order).to be_valid
        end
      end
    end

    describe "payment_status enum" do
      described_class.payment_statuses.each_key do |status|
        it "accepts #{status}" do
          order.payment_status = status
          expect(order).to be_valid
        end
      end
    end
  end

  describe "order number generation" do
    it "auto-generates an order number before creation" do
      order = create(:order)
      expect(order.order_number).to match(/\AORD-\d{8}-[A-Z0-9]{6}\z/)
    end

    it "does not overwrite an existing order number" do
      order = build(:order)
      order.order_number = "ORD-CUSTOM-001"
      order.save!
      expect(order.reload.order_number).to eq("ORD-CUSTOM-001")
    end

    it "generates unique order numbers for concurrent orders" do
      orders = Array.new(5) { create(:order) }
      expect(orders.map(&:order_number).uniq.size).to eq(5)
    end
  end

  describe ".address_snapshot" do
    it "returns a hash with address fields" do
      address = build(:address)
      snapshot = described_class.address_snapshot(address)

      expect(snapshot).to include(
        :full_name, :phone, :address_line_1, :address_line_2,
        :city, :state, :postal_code, :country
      )
    end

    it "copies the correct values" do
      address = build(:address, full_name: "Rahul Sharma", city: "Mumbai")
      snapshot = described_class.address_snapshot(address)

      expect(snapshot[:full_name]).to eq("Rahul Sharma")
      expect(snapshot[:city]).to eq("Mumbai")
    end
  end

  describe "idempotency_key uniqueness" do
    it "prevents duplicate idempotency keys" do
      create(:order, idempotency_key: "key-abc")

      duplicate = build(:order, idempotency_key: "key-abc")
      expect(duplicate).not_to be_valid
      expect(duplicate.errors[:idempotency_key]).to include("has already been taken")
    end

    it "allows multiple orders with nil idempotency_key" do
      expect do
        2.times { create(:order) }
      end.not_to raise_error
    end
  end
end
