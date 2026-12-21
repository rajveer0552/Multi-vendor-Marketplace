# frozen_string_literal: true

require "rails_helper"

RSpec.describe "Orders", type: :request do
  let(:customer)       { create(:user, role: :customer) }
  let(:other_customer) { create(:user, role: :customer) }
  let(:vendor)         { create(:user, role: :vendor) }
  let(:admin)          { create(:user, role: :admin) }

  let(:vendor_profile) { create(:vendor_profile, :approved) }
  let(:category)       { create(:category) }

  let(:product) do
    p = create(:product, :active, vendor_profile: vendor_profile, category: category, price: "500.00")
    p.inventory.update!(quantity: 10)
    p
  end

  let(:shipping_address) { create(:address, user: customer, default_shipping: true) }
  let(:billing_address)  { create(:address, user: customer, default_billing: true) }

  def add_to_cart(qty = 1)
    cart = customer.cart || Cart.create!(user: customer)
    cart.cart_items.create!(product: product, quantity: qty)
  end

  # ─────────────────────────────────────────────
  # POST /api/v1/orders/checkout_preview
  # ─────────────────────────────────────────────
  describe "POST /api/v1/orders/checkout_preview" do
    let(:valid_params) do
      {
        checkout: {
          shipping_address_id: shipping_address.id,
          billing_address_id: billing_address.id
        }
      }
    end

    context "when unauthenticated" do
      it "returns 401" do
        post "/api/v1/orders/checkout_preview", params: valid_params

        expect(response).to have_http_status(:unauthorized)
      end
    end

    context "when authenticated as a customer with a valid cart" do
      before do
        add_to_cart(2)
        login_as_user(customer)
      end

      it "returns 200 with a preview" do
        post "/api/v1/orders/checkout_preview", params: valid_params

        expect(response).to have_http_status(:ok)
        expect(response.parsed_body["preview"]).to be_present
      end

      it "calculates subtotal from backend prices" do
        post "/api/v1/orders/checkout_preview", params: valid_params

        expect(response.parsed_body["preview"]["subtotal"]).to eq("1000.00")
      end

      it "calculates 18% tax" do
        post "/api/v1/orders/checkout_preview", params: valid_params

        expect(response.parsed_body["preview"]["tax_amount"]).to eq("180.00")
      end

      it "returns total_amount" do
        post "/api/v1/orders/checkout_preview", params: valid_params

        expect(response.parsed_body["preview"]["total_amount"]).to eq("1180.00")
      end

      it "returns line_items with product snapshots" do
        post "/api/v1/orders/checkout_preview", params: valid_params

        items = response.parsed_body["preview"]["line_items"]
        expect(items.size).to eq(1)
        expect(items.first["product_name"]).to eq(product.name)
        expect(items.first["quantity"]).to eq(2)
      end

      it "returns shipping and billing address snapshots" do
        post "/api/v1/orders/checkout_preview", params: valid_params

        body = response.parsed_body["preview"]
        expect(body["shipping_address"]["city"]).to eq(shipping_address.city)
        expect(body["billing_address"]["city"]).to eq(billing_address.city)
      end
    end

    context "when cart is empty" do
      before { login_as_user(customer) }

      it "returns 422 with errors" do
        post "/api/v1/orders/checkout_preview", params: valid_params

        expect(response).to have_http_status(:unprocessable_content)
        expect(response.parsed_body["errors"]).to include("Your cart is empty")
      end
    end

    context "when shipping address is invalid" do
      before do
        add_to_cart
        login_as_user(customer)
      end

      it "returns 422 when shipping address doesn't belong to customer" do
        other_address = create(:address)
        post "/api/v1/orders/checkout_preview", params: {
          checkout: {
            shipping_address_id: other_address.id,
            billing_address_id: billing_address.id
          }
        }

        expect(response).to have_http_status(:unprocessable_content)
        expect(response.parsed_body["errors"]).to include("Shipping address not found")
      end
    end

    context "when insufficient stock" do
      before do
        add_to_cart(15)
        login_as_user(customer)
      end

      it "returns 422 with stock error" do
        post "/api/v1/orders/checkout_preview", params: valid_params

        expect(response).to have_http_status(:unprocessable_content)
        expect(response.parsed_body["errors"].first).to include("Only 10 unit")
      end
    end

    context "when authenticated as a vendor" do
      before { login_as_user(vendor) }

      it "returns 403" do
        post "/api/v1/orders/checkout_preview", params: valid_params

        expect(response).to have_http_status(:forbidden)
      end
    end

    context "when authenticated as an admin" do
      before { login_as_user(admin) }

      it "returns 403" do
        post "/api/v1/orders/checkout_preview", params: valid_params

        expect(response).to have_http_status(:forbidden)
      end
    end

    context "when checkout params are missing" do
      before { login_as_user(customer) }

      it "returns 400" do
        post "/api/v1/orders/checkout_preview", params: {}

        expect(response).to have_http_status(:bad_request)
      end
    end
  end

  # ─────────────────────────────────────────────
  # POST /api/v1/orders (place order)
  # ─────────────────────────────────────────────
  describe "POST /api/v1/orders" do
    let(:place_params) do
      {
        checkout: {
          shipping_address_id: shipping_address.id,
          billing_address_id: billing_address.id
        }
      }
    end

    context "when unauthenticated" do
      it "returns 401" do
        post "/api/v1/orders", params: place_params
        expect(response).to have_http_status(:unauthorized)
      end
    end

    context "when authenticated as a customer with valid cart" do
      before do
        add_to_cart(2)
        login_as_user(customer)
      end

      it "creates an order and returns 201" do
        post "/api/v1/orders", params: place_params

        expect(response).to have_http_status(:created)
        expect(response.parsed_body["order"]["order_number"]).to match(/\AORD-/)
      end

      it "reserves inventory" do
        expect { post "/api/v1/orders", params: place_params }
          .to change(InventoryReservation, :count).by(1)
      end

      it "is idempotent with same idempotency_key" do
        keyed = { checkout: place_params[:checkout].merge(idempotency_key: "test-key-99") }
        post "/api/v1/orders", params: keyed
        first_id = response.parsed_body["order"]["id"]

        post "/api/v1/orders", params: keyed
        second_id = response.parsed_body["order"]["id"]

        expect(first_id).to eq(second_id)
        expect(Order.count).to eq(1)
      end
    end

    context "when cart is empty" do
      before { login_as_user(customer) }

      it "returns 422" do
        post "/api/v1/orders", params: place_params
        expect(response).to have_http_status(:unprocessable_content)
      end
    end

    context "when vendor" do
      before { login_as_user(vendor) }

      it "returns 403" do
        post "/api/v1/orders", params: place_params
        expect(response).to have_http_status(:forbidden)
      end
    end
  end

  # ─────────────────────────────────────────────
  # GET /api/v1/orders
  # ─────────────────────────────────────────────
  describe "GET /api/v1/orders" do
    context "when unauthenticated" do
      it "returns 401" do
        get "/api/v1/orders"

        expect(response).to have_http_status(:unauthorized)
      end
    end

    context "when authenticated as a customer" do
      before { login_as_user(customer) }

      it "returns 200 with the customer's orders" do
        own_order   = create(:order, customer: customer)
        other_order = create(:order, customer: other_customer)

        get "/api/v1/orders"

        expect(response).to have_http_status(:ok)
        ids = response.parsed_body["orders"].pluck("id")
        expect(ids).to include(own_order.id)
        expect(ids).not_to include(other_order.id)
      end

      it "returns an empty list when no orders" do
        get "/api/v1/orders"

        expect(response.parsed_body["orders"]).to eq([])
      end
    end

    context "when authenticated as a vendor" do
      before { login_as_user(vendor) }

      it "returns 403" do
        get "/api/v1/orders"

        expect(response).to have_http_status(:forbidden)
      end
    end

    context "when authenticated as an admin" do
      before { login_as_user(admin) }

      it "returns 403" do
        get "/api/v1/orders"

        expect(response).to have_http_status(:forbidden)
      end
    end
  end

  # ─────────────────────────────────────────────
  # GET /api/v1/orders/:id
  # ─────────────────────────────────────────────
  describe "GET /api/v1/orders/:id" do
    let(:order) { create(:order, customer: customer) }

    context "when unauthenticated" do
      it "returns 401" do
        get "/api/v1/orders/#{order.id}"

        expect(response).to have_http_status(:unauthorized)
      end
    end

    context "when authenticated as the owner" do
      before { login_as_user(customer) }

      it "returns 200 with order details" do
        get "/api/v1/orders/#{order.id}"

        expect(response).to have_http_status(:ok)
        body = response.parsed_body["order"]
        expect(body["id"]).to eq(order.id)
        expect(body["order_number"]).to eq(order.order_number)
        expect(body["order_status"]).to eq("pending_payment")
        expect(body["payment_status"]).to eq("payment_pending")
      end

      it "returns expected fields" do
        get "/api/v1/orders/#{order.id}"

        body = response.parsed_body["order"]
        %w[id order_number currency subtotal shipping_amount tax_amount
           discount_amount total_amount order_status payment_status
           shipping_address billing_address items created_at].each do |field|
          expect(body).to have_key(field)
        end
      end
    end

    context "when authenticated as a different customer" do
      before { login_as_user(other_customer) }

      it "returns 403" do
        get "/api/v1/orders/#{order.id}"

        expect(response).to have_http_status(:forbidden)
      end
    end

    context "when order does not exist" do
      before { login_as_user(customer) }

      it "returns 404" do
        get "/api/v1/orders/999999"

        expect(response).to have_http_status(:not_found)
      end
    end
  end

  # ─────────────────────────────────────────────
  # POST /api/v1/orders/:id/cancel
  # ─────────────────────────────────────────────
  describe "POST /api/v1/orders/:id/cancel" do
    let(:order) { create(:order, customer: customer, order_status: :pending_payment) }

    context "when unauthenticated" do
      it "returns 401" do
        post "/api/v1/orders/#{order.id}/cancel"
        expect(response).to have_http_status(:unauthorized)
      end
    end

    context "when authenticated as the owner" do
      before { login_as_user(customer) }

      it "cancels the order and returns 200" do
        post "/api/v1/orders/#{order.id}/cancel"

        expect(response).to have_http_status(:ok)
        expect(response.parsed_body["order"]["order_status"]).to eq("cancelled")
      end

      it "returns 403 when order cannot be cancelled" do
        order.update!(order_status: :delivered)
        post "/api/v1/orders/#{order.id}/cancel"
        expect(response).to have_http_status(:forbidden)
      end
    end

    context "when different customer" do
      before { login_as_user(other_customer) }

      it "returns 403" do
        post "/api/v1/orders/#{order.id}/cancel"
        expect(response).to have_http_status(:forbidden)
      end
    end
  end
end
