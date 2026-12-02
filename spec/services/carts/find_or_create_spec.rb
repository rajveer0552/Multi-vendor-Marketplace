# frozen_string_literal: true

require "rails_helper"

RSpec.describe Carts::FindOrCreate do
  let(:customer) { create(:user, role: :customer) }
  let(:service) { described_class.new(user: customer) }

  it "creates a cart for the customer" do
    expect { service.call }.to change(Cart, :count).by(1)
  end

  it "returns the existing cart" do
    cart = create(:cart, user: customer)

    expect(service.call).to eq(cart)
  end

  it "does not create duplicate carts" do
    service.call

    expect { service.call }.not_to change(Cart, :count)
  end

  it "assigns the correct customer" do
    expect(service.call.user).to eq(customer)
  end
end
