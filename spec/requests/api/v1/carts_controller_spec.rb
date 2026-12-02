# frozen_string_literal: true

require "rails_helper"

RSpec.describe "Carts", type: :request do
  let(:customer) { create(:user, role: :customer) }

  describe "GET /api/v1/cart" do
    it "rejects unauthenticated users" do
      get "/api/v1/cart"

      expect(response).to have_http_status(:unauthorized)
    end

    it "returns the customer's cart" do
      login_as_user(customer)

      get "/api/v1/cart"

      expect(response).to have_http_status(:ok)
      expect(response.parsed_body["cart"]["items"]).to be_empty
    end

    it "creates only one cart" do
      login_as_user(customer)

      2.times { get "/api/v1/cart" }

      expect(Cart.where(user: customer).count).to eq(1)
    end

    it "rejects vendors" do
      login_as_user(create(:user, role: :vendor))

      get "/api/v1/cart"

      expect(response).to have_http_status(:forbidden)
    end

    it "rejects admins" do
      login_as_user(create(:user, role: :admin))

      get "/api/v1/cart"

      expect(response).to have_http_status(:forbidden)
    end

    it "returns only the current customer's cart" do
      create(:cart_item)
      login_as_user(customer)

      get "/api/v1/cart"

      expect(response.parsed_body["cart"]["items"]).to be_empty
    end
  end

  describe "DELETE /api/v1/cart/clear" do
    it "clears the customer's cart" do
      cart = create(:cart, user: customer)
      create(:cart_item, cart: cart)
      login_as_user(customer)

      delete "/api/v1/cart/clear"

      expect(response).to have_http_status(:ok)
      expect(cart.cart_items.reload).to be_empty
    end

    it "rejects unauthenticated users" do
      delete "/api/v1/cart/clear"

      expect(response).to have_http_status(:unauthorized)
    end
  end
end
