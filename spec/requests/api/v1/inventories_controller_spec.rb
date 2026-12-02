# frozen_string_literal: true

require "rails_helper"

RSpec.describe "Api::V1::Inventories", type: :request do
  let(:inventory) { create(:inventory, quantity: 100) }
  let(:owner) { inventory.product.vendor_profile.user }
  let(:other_vendor) { create(:vendor_profile, :approved).user }
  let(:admin) { create(:user, role: :admin) }
  let(:customer) { create(:user, role: :customer) }

  let(:adjustment_params) do
    {
      adjustment: {
        movement_type: "stock_in",
        quantity: 25,
        reason: "New warehouse stock"
      }
    }
  end

  describe "GET /api/v1/inventories" do
    it "rejects unauthenticated users" do
      get "/api/v1/inventories"

      expect(response).to have_http_status(:unauthorized)
    end

    it "rejects customers" do
      login_as_user(customer)

      get "/api/v1/inventories"

      expect(response).to have_http_status(:forbidden)
    end

    it "returns only the vendor's inventories" do
      create(:inventory)
      login_as_user(owner)

      get "/api/v1/inventories"

      expect(response).to have_http_status(:ok)
      expect(response.parsed_body["inventories"].pluck("id"))
        .to contain_exactly(inventory.id)
    end

    it "returns all inventories for admins" do
      other_inventory = create(:inventory)
      inventory
      login_as_user(admin)

      get "/api/v1/inventories"

      expect(response.parsed_body["inventories"].pluck("id"))
        .to contain_exactly(inventory.id, other_inventory.id)
    end

    it "filters out-of-stock inventories" do
      inventory.update!(quantity: 0)
      create(:inventory, quantity: 100)
      login_as_user(admin)

      get "/api/v1/inventories",
          params: { stock_status: "out_of_stock" }

      expect(response.parsed_body["inventories"].pluck("id"))
        .to contain_exactly(inventory.id)
    end
  end

  describe "GET /api/v1/inventories/:id" do
    it "allows the inventory owner" do
      login_as_user(owner)

      get "/api/v1/inventories/#{inventory.id}"

      expect(response).to have_http_status(:ok)
      expect(response.parsed_body["inventory"]["quantity"]).to eq(100)
    end

    it "rejects other vendors" do
      login_as_user(other_vendor)

      get "/api/v1/inventories/#{inventory.id}"

      expect(response).to have_http_status(:forbidden)
    end
  end

  describe "POST /api/v1/inventories/:id/adjust" do
    it "allows the owner to add stock" do
      login_as_user(owner)

      post "/api/v1/inventories/#{inventory.id}/adjust",
           params: adjustment_params

      expect(response).to have_http_status(:ok)
      expect(inventory.reload.quantity).to eq(125)
    end

    it "rejects other vendors" do
      login_as_user(other_vendor)

      post "/api/v1/inventories/#{inventory.id}/adjust",
           params: adjustment_params

      expect(response).to have_http_status(:forbidden)
    end

    it "rejects admin adjustments" do
      login_as_user(admin)

      post "/api/v1/inventories/#{inventory.id}/adjust",
           params: adjustment_params

      expect(response).to have_http_status(:forbidden)
    end

    it "rejects insufficient stock adjustments" do
      login_as_user(owner)
      adjustment_params[:adjustment][:movement_type] = "stock_out"
      adjustment_params[:adjustment][:quantity] = 200

      post "/api/v1/inventories/#{inventory.id}/adjust",
           params: adjustment_params

      expect(response).to have_http_status(:unprocessable_entity)
      expect(inventory.reload.quantity).to eq(100)
    end
  end

  describe "PATCH /api/v1/inventories/:id" do
    it "allows the owner to update the threshold" do
      login_as_user(owner)

      patch "/api/v1/inventories/#{inventory.id}",
            params: { inventory: { low_stock_threshold: 25 } }

      expect(response).to have_http_status(:ok)
      expect(inventory.reload.low_stock_threshold).to eq(25)
    end

    it "ignores direct stock quantity changes" do
      login_as_user(owner)

      patch "/api/v1/inventories/#{inventory.id}",
            params: { inventory: { low_stock_threshold: 25, quantity: 999 } }

      expect(response).to have_http_status(:ok)
      expect(inventory.reload.quantity).to eq(100)
    end

    it "rejects other vendors" do
      login_as_user(other_vendor)

      patch "/api/v1/inventories/#{inventory.id}",
            params: { inventory: { low_stock_threshold: 25 } }

      expect(response).to have_http_status(:forbidden)
    end
  end

  describe "GET /api/v1/inventories/:id/movements" do
    it "returns movement history for the owner" do
      login_as_user(owner)

      post "/api/v1/inventories/#{inventory.id}/adjust",
           params: adjustment_params

      get "/api/v1/inventories/#{inventory.id}/movements"

      expect(response).to have_http_status(:ok)
      expect(response.parsed_body["movements"].size).to eq(1)
    end

    it "allows admins to view movement history" do
      login_as_user(admin)

      get "/api/v1/inventories/#{inventory.id}/movements"

      expect(response).to have_http_status(:ok)
    end

    it "rejects other vendors" do
      login_as_user(other_vendor)

      get "/api/v1/inventories/#{inventory.id}/movements"

      expect(response).to have_http_status(:forbidden)
    end
  end
end
