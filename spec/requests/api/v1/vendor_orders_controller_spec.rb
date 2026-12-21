# frozen_string_literal: true

require "rails_helper"

RSpec.describe "VendorOrders", type: :request do
  let(:vendor_profile) { create(:vendor_profile, :approved) }
  let(:vendor)         { vendor_profile.user }
  let(:other_vendor)   { create(:vendor_profile, :approved).user }
  let(:customer)       { create(:user, role: :customer) }
  let(:admin)          { create(:user, role: :admin) }
  let(:order)          { create(:order, customer: customer) }

  let(:vendor_order) do
    create(:vendor_order, order: order, vendor_profile: vendor_profile,
                          fulfilment_status: :pending)
  end

  describe "GET /api/v1/vendor_orders" do
    context "when unauthenticated" do
      it "returns 401" do
        get "/api/v1/vendor_orders"
        expect(response).to have_http_status(:unauthorized)
      end
    end

    context "when authenticated as a vendor" do
      before { login_as_user(vendor) }

      it "returns only own vendor orders" do
        own   = vendor_order
        other = create(:vendor_order, vendor_profile: create(:vendor_profile, :approved))

        get "/api/v1/vendor_orders"

        expect(response).to have_http_status(:ok)
        ids = response.parsed_body["vendor_orders"].pluck("id")
        expect(ids).to include(own.id)
        expect(ids).not_to include(other.id)
      end
    end

    context "when authenticated as a customer" do
      before { login_as_user(customer) }

      it "returns 403" do
        get "/api/v1/vendor_orders"
        expect(response).to have_http_status(:forbidden)
      end
    end
  end

  describe "GET /api/v1/vendor_orders/:id" do
    before { vendor_order }

    context "when authenticated as the owner vendor" do
      before { login_as_user(vendor) }

      it "returns the vendor order" do
        get "/api/v1/vendor_orders/#{vendor_order.id}"

        expect(response).to have_http_status(:ok)
        expect(response.parsed_body["vendor_order"]["id"]).to eq(vendor_order.id)
      end
    end

    context "when authenticated as a different vendor" do
      before { login_as_user(other_vendor) }

      it "returns 403" do
        get "/api/v1/vendor_orders/#{vendor_order.id}"
        expect(response).to have_http_status(:forbidden)
      end
    end
  end

  describe "PATCH /api/v1/vendor_orders/:id/advance" do
    before { vendor_order }

    context "when authenticated as the owner vendor" do
      before { login_as_user(vendor) }

      it "advances fulfilment status to processing" do
        patch "/api/v1/vendor_orders/#{vendor_order.id}/advance",
              params: { to_status: "processing" }

        expect(response).to have_http_status(:ok)
        expect(response.parsed_body["vendor_order"]["fulfilment_status"]).to eq("processing")
      end

      it "returns 422 for invalid transition" do
        patch "/api/v1/vendor_orders/#{vendor_order.id}/advance",
              params: { to_status: "delivered" }

        expect(response).to have_http_status(:unprocessable_content)
      end
    end

    context "when authenticated as a different vendor" do
      before { login_as_user(other_vendor) }

      it "returns 403" do
        patch "/api/v1/vendor_orders/#{vendor_order.id}/advance",
              params: { to_status: "processing" }

        expect(response).to have_http_status(:forbidden)
      end
    end

    context "when authenticated as a customer" do
      before { login_as_user(customer) }

      it "returns 403" do
        patch "/api/v1/vendor_orders/#{vendor_order.id}/advance",
              params: { to_status: "processing" }

        expect(response).to have_http_status(:forbidden)
      end
    end
  end
end
