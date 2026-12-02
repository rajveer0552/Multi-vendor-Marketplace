# frozen_string_literal: true

require "rails_helper"

RSpec.describe Carts::Mutation do
  let(:cart) { create(:cart) }
  let(:product) { create(:product, :active, price: 500) }
  let(:service) { described_class.new(cart: cart) }

  before do
    product.inventory.update!(quantity: 100)
  end

  def add_product(quantity = 1)
    service.add(product_id: product.id, quantity: quantity)
  end

  describe "#add" do
    it "creates a cart item" do
      expect { add_product }.to change(CartItem, :count).by(1)
    end

    it "sets the requested quantity" do
      expect(add_product(3).quantity).to eq(3)
    end

    it "increments an existing item" do
      add_product(2)

      expect(add_product(3).quantity).to eq(5)
    end

    it "does not create duplicate items" do
      add_product

      expect { add_product }.not_to change(CartItem, :count)
    end

    it "rejects zero quantity" do
      expect { add_product(0) }.to raise_error(ActiveRecord::RecordInvalid)
    end

    it "rejects negative quantity" do
      expect { add_product(-1) }.to raise_error(ActiveRecord::RecordInvalid)
    end

    it "rejects decimal quantity" do
      expect { add_product(1.5) }.to raise_error(ActiveRecord::RecordInvalid)
    end

    it "rejects excessive quantity" do
      expect { add_product(1000) }.to raise_error(ActiveRecord::RecordInvalid)
    end

    it "rejects insufficient stock" do
      expect { add_product(101) }.to raise_error(ActiveRecord::RecordInvalid)
    end

    it "rejects out-of-stock products" do
      product.inventory.update!(quantity: 0)

      expect { add_product }.to raise_error(ActiveRecord::RecordInvalid)
    end

    it "rejects inactive products" do
      product.update!(status: :inactive)

      expect { add_product }.to raise_error(ActiveRecord::RecordNotFound)
    end

    it "rejects draft products" do
      product.update!(status: :draft)

      expect { add_product }.to raise_error(ActiveRecord::RecordNotFound)
    end

    it "does not reduce inventory quantity" do
      expect { add_product(5) }
        .not_to(change { product.inventory.reload.quantity })
    end

    it "does not reserve inventory" do
      expect { add_product(5) }
        .not_to(change { product.inventory.reload.reserved_quantity })
    end

    it "preserves the original quantity when adding fails" do
      item = add_product(5)

      expect { add_product(100) }.to raise_error(ActiveRecord::RecordInvalid)
      expect(item.reload.quantity).to eq(5)
    end
  end

  describe "#update" do
    let!(:item) { add_product(2) }

    it "updates the item quantity" do
      service.update(item_id: item.id, quantity: 5)

      expect(item.reload.quantity).to eq(5)
    end

    it "reduces the item quantity" do
      service.update(item_id: item.id, quantity: 1)

      expect(item.reload.quantity).to eq(1)
    end

    it "rejects insufficient stock" do
      expect do
        service.update(item_id: item.id, quantity: 101)
      end.to raise_error(ActiveRecord::RecordInvalid)
    end

    it "rejects another customer's item" do
      other_item = create(:cart_item)

      expect do
        service.update(item_id: other_item.id, quantity: 2)
      end.to raise_error(ActiveRecord::RecordNotFound)
    end
  end

  describe "#remove" do
    it "removes a cart item" do
      item = add_product

      expect { service.remove(item_id: item.id) }
        .to change(CartItem, :count).by(-1)
    end

    it "rejects another customer's item" do
      other_item = create(:cart_item)

      expect do
        service.remove(item_id: other_item.id)
      end.to raise_error(ActiveRecord::RecordNotFound)
    end
  end

  describe "#clear" do
    it "removes all cart items" do
      add_product
      create(:cart_item, cart: cart)

      service.clear

      expect(cart.cart_items.reload).to be_empty
    end

    it "preserves another customer's cart" do
      other_item = create(:cart_item)

      service.clear

      expect(CartItem.exists?(other_item.id)).to be(true)
    end
  end
end
