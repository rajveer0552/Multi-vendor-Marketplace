# frozen_string_literal: true

require "rails_helper"

RSpec.describe "Addresses", type: :request do
  let(:customer)       { create(:user, role: :customer) }
  let(:other_customer) { create(:user, role: :customer) }
  let(:vendor)         { create(:user, role: :vendor) }
  let(:admin)          { create(:user, role: :admin) }

  let(:valid_params) do
    {
      address: {
        full_name: "Rahul Sharma",
        phone: "9876543210",
        address_line_1: "123 MG Road",
        address_line_2: "Near Central Mall",
        city: "Mumbai",
        state: "Maharashtra",
        postal_code: "400001",
        country: "IN"
      }
    }
  end

  # ─────────────────────────────────────────────
  # GET /api/v1/addresses
  # ─────────────────────────────────────────────
  describe "GET /api/v1/addresses" do
    context "when unauthenticated" do
      it "returns 401" do
        get "/api/v1/addresses"

        expect(response).to have_http_status(:unauthorized)
      end
    end

    context "when authenticated as a customer" do
      before { login_as_user(customer) }

      it "returns an empty list when no addresses exist" do
        get "/api/v1/addresses"

        expect(response).to have_http_status(:ok)
        expect(response.parsed_body["addresses"]).to eq([])
      end

      it "returns only the customer's own addresses" do
        own          = create(:address, user: customer)
        other_addr   = create(:address, user: other_customer)

        get "/api/v1/addresses"

        ids = response.parsed_body["addresses"].pluck("id")
        expect(ids).to include(own.id)
        expect(ids).not_to include(other_addr.id)
      end

      it "returns addresses ordered by created_at" do
        first  = create(:address, user: customer)
        second = create(:address, user: customer)

        get "/api/v1/addresses"

        ids = response.parsed_body["addresses"].pluck("id")
        expect(ids).to eq([first.id, second.id])
      end
    end

    context "when authenticated as a vendor" do
      before { login_as_user(vendor) }

      it "returns 403" do
        get "/api/v1/addresses"

        expect(response).to have_http_status(:forbidden)
      end
    end

    context "when authenticated as an admin" do
      before { login_as_user(admin) }

      it "returns 403" do
        get "/api/v1/addresses"

        expect(response).to have_http_status(:forbidden)
      end
    end
  end

  # ─────────────────────────────────────────────
  # POST /api/v1/addresses
  # ─────────────────────────────────────────────
  describe "POST /api/v1/addresses" do
    context "when unauthenticated" do
      it "returns 401" do
        post "/api/v1/addresses", params: valid_params

        expect(response).to have_http_status(:unauthorized)
      end
    end

    context "when authenticated as a customer" do
      before { login_as_user(customer) }

      it "creates an address and returns 201" do
        post "/api/v1/addresses", params: valid_params

        expect(response).to have_http_status(:created)
        expect(response.parsed_body["address"]["full_name"]).to eq("Rahul Sharma")
      end

      it "sets both defaults for the first address" do
        post "/api/v1/addresses", params: valid_params

        body = response.parsed_body["address"]
        expect(body["default_shipping"]).to be(true)
        expect(body["default_billing"]).to be(true)
      end

      it "does not set defaults for a second address" do
        create(:address, user: customer, default_shipping: true, default_billing: true)

        post "/api/v1/addresses", params: valid_params

        body = response.parsed_body["address"]
        expect(body["default_shipping"]).to be(false)
        expect(body["default_billing"]).to be(false)
      end

      it "returns 422 on validation failure" do
        post "/api/v1/addresses", params: {
          address: valid_params[:address].merge(phone: "123")
        }

        expect(response).to have_http_status(:unprocessable_content)
        expect(response.parsed_body["errors"]).not_to be_empty
      end

      it "returns 422 when required fields are missing" do
        post "/api/v1/addresses", params: { address: { country: "IN" } }

        expect(response).to have_http_status(:unprocessable_content)
      end

      it "rejects an unsupported country" do
        post "/api/v1/addresses", params: {
          address: valid_params[:address].merge(country: "US")
        }

        expect(response).to have_http_status(:unprocessable_content)
      end
    end

    context "when authenticated as a vendor" do
      before { login_as_user(vendor) }

      it "returns 403" do
        post "/api/v1/addresses", params: valid_params

        expect(response).to have_http_status(:forbidden)
      end
    end

    context "when authenticated as an admin" do
      before { login_as_user(admin) }

      it "returns 403" do
        post "/api/v1/addresses", params: valid_params

        expect(response).to have_http_status(:forbidden)
      end
    end
  end

  # ─────────────────────────────────────────────
  # GET /api/v1/addresses/:id
  # ─────────────────────────────────────────────
  describe "GET /api/v1/addresses/:id" do
    let(:address) { create(:address, user: customer) }

    context "when unauthenticated" do
      it "returns 401" do
        get "/api/v1/addresses/#{address.id}"

        expect(response).to have_http_status(:unauthorized)
      end
    end

    context "when authenticated as the owner" do
      before { login_as_user(customer) }

      it "returns the address" do
        get "/api/v1/addresses/#{address.id}"

        expect(response).to have_http_status(:ok)
        expect(response.parsed_body["address"]["id"]).to eq(address.id)
      end

      it "returns all expected fields" do
        get "/api/v1/addresses/#{address.id}"

        body = response.parsed_body["address"]
        %w[id full_name phone address_line_1 city state postal_code country
           default_shipping default_billing created_at updated_at].each do |field|
          expect(body).to have_key(field)
        end
      end
    end

    context "when authenticated as a different customer" do
      before { login_as_user(other_customer) }

      it "returns 403" do
        get "/api/v1/addresses/#{address.id}"

        expect(response).to have_http_status(:forbidden)
      end
    end

    context "when the address does not exist" do
      before { login_as_user(customer) }

      it "returns 404" do
        get "/api/v1/addresses/999999"

        expect(response).to have_http_status(:not_found)
      end
    end
  end

  # ─────────────────────────────────────────────
  # PATCH /api/v1/addresses/:id
  # ─────────────────────────────────────────────
  describe "PATCH /api/v1/addresses/:id" do
    let(:address) { create(:address, user: customer) }

    context "when unauthenticated" do
      it "returns 401" do
        patch "/api/v1/addresses/#{address.id}", params: valid_params

        expect(response).to have_http_status(:unauthorized)
      end
    end

    context "when authenticated as the owner" do
      before { login_as_user(customer) }

      it "updates the address" do
        patch "/api/v1/addresses/#{address.id}", params: {
          address: { city: "Pune" }
        }

        expect(response).to have_http_status(:ok)
        expect(response.parsed_body["address"]["city"]).to eq("Pune")
        expect(address.reload.city).to eq("Pune")
      end

      it "returns 422 on invalid data" do
        patch "/api/v1/addresses/#{address.id}", params: {
          address: { postal_code: "ABC" }
        }

        expect(response).to have_http_status(:unprocessable_content)
      end
    end

    context "when authenticated as a different customer" do
      before { login_as_user(other_customer) }

      it "returns 403" do
        patch "/api/v1/addresses/#{address.id}", params: { address: { city: "Pune" } }

        expect(response).to have_http_status(:forbidden)
      end
    end

    context "when authenticated as a vendor" do
      before { login_as_user(vendor) }

      it "returns 403" do
        patch "/api/v1/addresses/#{address.id}", params: { address: { city: "Pune" } }

        expect(response).to have_http_status(:forbidden)
      end
    end
  end

  # ─────────────────────────────────────────────
  # DELETE /api/v1/addresses/:id
  # ─────────────────────────────────────────────
  describe "DELETE /api/v1/addresses/:id" do
    context "when unauthenticated" do
      it "returns 401" do
        address = create(:address, user: customer)
        delete "/api/v1/addresses/#{address.id}"

        expect(response).to have_http_status(:unauthorized)
      end
    end

    context "when authenticated as the owner" do
      before { login_as_user(customer) }

      it "destroys the address and returns 204" do
        address = create(:address, user: customer)
        delete "/api/v1/addresses/#{address.id}"

        expect(response).to have_http_status(:no_content)
        expect(Address.exists?(address.id)).to be(false)
      end

      it "promotes the next address when deleting the default" do
        default_addr = create(:address, user: customer,
                                        default_shipping: true,
                                        default_billing: true)
        backup = create(:address, user: customer)

        delete "/api/v1/addresses/#{default_addr.id}"

        expect(backup.reload.default_shipping).to be(true)
        expect(backup.reload.default_billing).to be(true)
      end

      it "does not promote if there is no other address" do
        only_address = create(:address, user: customer,
                                        default_shipping: true,
                                        default_billing: true)

        expect { delete "/api/v1/addresses/#{only_address.id}" }
          .to change(Address, :count).by(-1)

        expect(response).to have_http_status(:no_content)
      end
    end

    context "when authenticated as a different customer" do
      before { login_as_user(other_customer) }

      it "returns 403" do
        address = create(:address, user: customer)
        delete "/api/v1/addresses/#{address.id}"

        expect(response).to have_http_status(:forbidden)
        expect(Address.exists?(address.id)).to be(true)
      end
    end
  end

  # ─────────────────────────────────────────────
  # PATCH /api/v1/addresses/:id/set_default_shipping
  # ─────────────────────────────────────────────
  describe "PATCH /api/v1/addresses/:id/set_default_shipping" do
    let!(:existing_default) do
      create(:address, user: customer, default_shipping: true)
    end
    let!(:new_address) { create(:address, user: customer) }

    context "when unauthenticated" do
      it "returns 401" do
        patch "/api/v1/addresses/#{new_address.id}/set_default_shipping"

        expect(response).to have_http_status(:unauthorized)
      end
    end

    context "when authenticated as the owner" do
      before { login_as_user(customer) }

      it "sets the new default and returns 200" do
        patch "/api/v1/addresses/#{new_address.id}/set_default_shipping"

        expect(response).to have_http_status(:ok)
        expect(response.parsed_body["address"]["default_shipping"]).to be(true)
      end

      it "clears the previous default shipping address" do
        patch "/api/v1/addresses/#{new_address.id}/set_default_shipping"

        expect(existing_default.reload.default_shipping).to be(false)
        expect(new_address.reload.default_shipping).to be(true)
      end
    end

    context "when authenticated as a different customer" do
      before { login_as_user(other_customer) }

      it "returns 403" do
        patch "/api/v1/addresses/#{new_address.id}/set_default_shipping"

        expect(response).to have_http_status(:forbidden)
      end
    end

    context "when authenticated as a vendor" do
      before { login_as_user(vendor) }

      it "returns 403" do
        patch "/api/v1/addresses/#{new_address.id}/set_default_shipping"

        expect(response).to have_http_status(:forbidden)
      end
    end
  end

  # ─────────────────────────────────────────────
  # PATCH /api/v1/addresses/:id/set_default_billing
  # ─────────────────────────────────────────────
  describe "PATCH /api/v1/addresses/:id/set_default_billing" do
    let!(:existing_default) do
      create(:address, user: customer, default_billing: true)
    end
    let!(:new_address) { create(:address, user: customer) }

    context "when unauthenticated" do
      it "returns 401" do
        patch "/api/v1/addresses/#{new_address.id}/set_default_billing"

        expect(response).to have_http_status(:unauthorized)
      end
    end

    context "when authenticated as the owner" do
      before { login_as_user(customer) }

      it "sets the new default billing and returns 200" do
        patch "/api/v1/addresses/#{new_address.id}/set_default_billing"

        expect(response).to have_http_status(:ok)
        expect(response.parsed_body["address"]["default_billing"]).to be(true)
      end

      it "clears the previous default billing address" do
        patch "/api/v1/addresses/#{new_address.id}/set_default_billing"

        expect(existing_default.reload.default_billing).to be(false)
        expect(new_address.reload.default_billing).to be(true)
      end
    end

    context "when authenticated as a different customer" do
      before { login_as_user(other_customer) }

      it "returns 403" do
        patch "/api/v1/addresses/#{new_address.id}/set_default_billing"

        expect(response).to have_http_status(:forbidden)
      end
    end
  end
end
