# frozen_string_literal: true

require "rails_helper"

RSpec.describe Cart, type: :model do
  subject(:cart) { build(:cart) }

  describe "associations" do
    it { is_expected.to belong_to(:user) }
    it { is_expected.to have_many(:cart_items).dependent(:destroy) }
    it { is_expected.to have_many(:products).through(:cart_items) }
  end

  describe "validations" do
    it { is_expected.to validate_uniqueness_of(:user_id) }

    it "allows a customer cart" do
      expect(cart).to be_valid
    end

    it "rejects a vendor cart" do
      cart.user = create(:user, role: :vendor)

      expect(cart).not_to be_valid
    end

    it "rejects an admin cart" do
      cart.user = create(:user, role: :admin)

      expect(cart).not_to be_valid
    end
  end

  describe "#total_quantity" do
    it "returns zero for an empty cart" do
      expect(cart.total_quantity).to eq(0)
    end

    it "returns the combined item quantity" do
      saved_cart = create(:cart)
      create(:cart_item, cart: saved_cart, quantity: 2)
      create(:cart_item, cart: saved_cart, quantity: 3)

      expect(saved_cart.total_quantity).to eq(5)
    end
  end

  describe "#subtotal" do
    it "returns zero for an empty cart" do
      expect(cart.subtotal).to eq(0)
    end

    it "calculates the combined subtotal" do
      saved_cart = create(:cart)
      product = create(:product, price: 250)
      create(:cart_item, cart: saved_cart, product: product, quantity: 3)

      expect(saved_cart.subtotal).to eq(750)
    end
  end
end
