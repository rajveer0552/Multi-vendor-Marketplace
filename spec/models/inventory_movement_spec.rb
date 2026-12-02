# frozen_string_literal: true

require "rails_helper"

RSpec.describe InventoryMovement, type: :model do
  subject(:movement) { build(:inventory_movement) }

  describe "associations" do
    it { is_expected.to belong_to(:inventory) }
    it { is_expected.to belong_to(:performed_by).class_name("User") }
  end

  describe "validations" do
    it { is_expected.to validate_presence_of(:reason) }

    it do
      expect(movement).to validate_length_of(:reason)
        .is_at_most(500)
    end

    it do
      expect(movement).to validate_numericality_of(:quantity)
        .only_integer
        .is_greater_than(0)
    end

    it "accepts a valid stock movement" do
      expect(movement).to be_valid
    end

    it "rejects inconsistent stock quantities" do
      movement.quantity_after = 99

      expect(movement).not_to be_valid
    end

    it "rejects negative stock balances" do
      movement.quantity_after = -1

      expect(movement).not_to be_valid
    end

    it "accepts a valid stock-out movement" do
      movement.movement_type = :stock_out
      movement.quantity_before = 20
      movement.quantity_after = 10

      expect(movement).to be_valid
    end
  end
end
