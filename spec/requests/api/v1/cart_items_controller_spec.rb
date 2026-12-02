# frozen_string_literal: true

require "rails_helper"

RSpec.describe "Cart Items", type: :request do
  let(:customer) { create(:user, role: :customer) }
  let(:product) { create(:product, :active, price: 500) }

  before do
    product.inventory.update!(quantity: 100)
  end

  def add_product(quantity = 1)
    post "/api/v1/cart/items", params: {
      cart_item: {
        product_id: product.id,
        quantity: quantity
      }
    }
  end

  describe "POST /api/v1/cart/items" do
    it "rejects unauthenticated users" do
      add_product

      expect(response).to have_http_status(:unauthorized)
    end

    context "when authenticated as a customer" do
      before { login_as_user(customer) }

      it "adds a product to the cart" do
        add_product(2)

        expect(response).to have_http_status(:created)
        expect(response.parsed_body["cart"]["total_quantity"]).to eq(2)
      end

      it "returns the correct subtotal" do
        add_product(2)

        expect(response.parsed_body["cart"]["subtotal"]).to eq("1000.0")
      end

      it "increments the quantity for duplicate products" do
        add_product(2)
        add_product(3)

        expect(response.parsed_body["cart"]["total_quantity"]).to eq(5)
        expect(response.parsed_body["cart"]["item_count"]).to eq(1)
      end

      it "rejects insufficient stock" do
        add_product(101)

        expect(response).to have_http_status(:unprocessable_entity)
      end

      it "rejects invalid quantities" do
        add_product(0)

        expect(response).to have_http_status(:unprocessable_entity)
      end

      it "rejects inactive products" do
        product.update!(status: :inactive)
        add_product

        expect(response).to have_http_status(:not_found)
      end
    end
  end

  describe "PATCH /api/v1/cart/items/:id" do
    let(:cart) { create(:cart, user: customer) }

    let(:item) do
      create(:cart_item, cart: cart, product: product)
    end

    before { login_as_user(customer) }

    it "updates the item quantity" do
      patch "/api/v1/cart/items/#{item.id}",
            params: { cart_item: { quantity: 5 } }

      expect(response).to have_http_status(:ok)
      expect(item.reload.quantity).to eq(5)
    end

    it "rejects another customer's cart item" do
      other_item = create(:cart_item)

      patch "/api/v1/cart/items/#{other_item.id}",
            params: { cart_item: { quantity: 5 } }

      expect(response).to have_http_status(:not_found)
    end
  end

  describe "DELETE /api/v1/cart/items/:id" do
    before { login_as_user(customer) }

    it "removes an owned cart item" do
      cart = create(:cart, user: customer)
      item = create(:cart_item, cart: cart)

      delete "/api/v1/cart/items/#{item.id}"

      expect(response).to have_http_status(:ok)
      expect(CartItem.exists?(item.id)).to be(false)
    end

    it "rejects another customer's cart item" do
      other_item = create(:cart_item)

      delete "/api/v1/cart/items/#{other_item.id}"

      expect(response).to have_http_status(:not_found)
    end
  end
end
