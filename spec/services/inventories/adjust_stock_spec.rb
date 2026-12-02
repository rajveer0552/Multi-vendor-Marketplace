# frozen_string_literal: true

require "rails_helper"

RSpec.describe Inventories::AdjustStock do
  let(:inventory) do
    create(:inventory, quantity: 100, reserved_quantity: 20)
  end

  let(:actor) { inventory.product.vendor_profile.user }

  def adjust_stock(type, quantity, reason = "Warehouse adjustment")
    described_class.new(
      inventory: inventory,
      actor: actor,
      attributes: {
        movement_type: type,
        quantity: quantity,
        reason: reason
      }
    ).call
  end

  describe "#call" do
    it "increases total stock" do
      adjust_stock("stock_in", 50)

      expect(inventory.reload.quantity).to eq(150)
    end

    it "decreases total stock" do
      adjust_stock("stock_out", 30)

      expect(inventory.reload.quantity).to eq(70)
    end

    it "does not change reserved stock" do
      adjust_stock("stock_out", 10)

      expect(inventory.reload.reserved_quantity).to eq(20)
    end

    it "creates stock movement history" do
      expect do
        adjust_stock("stock_in", 10)
      end.to change(InventoryMovement, :count).by(1)
    end

    it "records before and after quantities" do
      adjust_stock("stock_in", 10)

      movement = inventory.inventory_movements.last

      expect(movement.quantity_before).to eq(100)
      expect(movement.quantity_after).to eq(110)
      expect(movement.performed_by).to eq(actor)
    end

    it "rejects stock removal exceeding available stock" do
      expect do
        adjust_stock("stock_out", 81)
      end.to raise_error(ActiveRecord::RecordInvalid)
    end

    it "allows removal of all available stock" do
      adjust_stock("stock_out", 80)

      expect(inventory.reload.available_quantity).to eq(0)
    end

    it "rejects negative quantities" do
      expect do
        adjust_stock("stock_in", -10)
      end.to raise_error(ActiveRecord::RecordInvalid)
    end

    it "rejects zero quantities" do
      expect do
        adjust_stock("stock_in", 0)
      end.to raise_error(ActiveRecord::RecordInvalid)
    end

    it "rejects decimal quantities" do
      expect do
        adjust_stock("stock_in", "10.5")
      end.to raise_error(ActiveRecord::RecordInvalid)
    end

    it "rejects invalid movement types" do
      expect do
        adjust_stock("invalid", 10)
      end.to raise_error(ActiveRecord::RecordInvalid)
    end

    it "rejects empty reasons" do
      expect do
        adjust_stock("stock_in", 10, "")
      end.to raise_error(ActiveRecord::RecordInvalid)
    end

    it "preserves stock after an invalid adjustment" do
      expect do
        adjust_stock("stock_out", 200)
      end.to raise_error(ActiveRecord::RecordInvalid)

      expect(inventory.reload.quantity).to eq(100)
    end

    it "does not create history for failed adjustments" do
      inventory

      expect do
        expect do
          adjust_stock("stock_out", 200)
        end.to raise_error(ActiveRecord::RecordInvalid)
      end.not_to change(InventoryMovement, :count)
    end

    it "rolls back stock when movement creation fails" do
      service = described_class.new(
        inventory: inventory,
        actor: nil,
        attributes: { movement_type: "stock_in", quantity: 10, reason: "New stock" }
      )

      expect { service.call }.to raise_error(ActiveRecord::RecordInvalid)
      expect(inventory.reload.quantity).to eq(100)
      expect(inventory.inventory_movements).to be_empty
    end
  end
end
