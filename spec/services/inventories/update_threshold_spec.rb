# frozen_string_literal: true

require "rails_helper"

RSpec.describe Inventories::UpdateThreshold do
  let(:inventory) { create(:inventory) }

  def update_threshold(value)
    described_class.new(
      inventory: inventory,
      threshold: value
    ).call
  end

  it "updates the low-stock threshold" do
    update_threshold(25)

    expect(inventory.reload.low_stock_threshold).to eq(25)
  end

  it "allows a zero threshold" do
    update_threshold(0)

    expect(inventory.reload.low_stock_threshold).to eq(0)
  end

  it "rejects negative thresholds" do
    expect do
      update_threshold(-1)
    end.to raise_error(ActiveRecord::RecordInvalid)
  end

  it "rejects decimal thresholds" do
    expect do
      update_threshold("2.5")
    end.to raise_error(ActiveRecord::RecordInvalid)
  end

  it "rejects missing thresholds" do
    expect do
      update_threshold(nil)
    end.to raise_error(ActiveRecord::RecordInvalid)
  end
end
