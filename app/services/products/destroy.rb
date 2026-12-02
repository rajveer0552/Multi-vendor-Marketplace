# frozen_string_literal: true

module Products
  class Destroy
    def initialize(product:)
      @product = product
    end

    def call
      @product.with_lock do
        validate_product!

        inventory = @product.inventory

        inventory&.with_lock do
          validate_inventory!(inventory)
          inventory.destroy!
        end

        @product.association(:inventory).reset
        @product.destroy!
      end
    end

    private

    def validate_product!
      return if @product.draft?

      @product.errors.add(:base, "Only draft products can be deleted")

      raise ActiveRecord::RecordInvalid, @product
    end

    def validate_inventory!(inventory)
      return if inventory.quantity.zero? &&
                inventory.reserved_quantity.zero? &&
                !inventory.inventory_movements.exists?

      @product.errors.add(
        :base,
        "Products with stock or inventory history cannot be deleted"
      )

      raise ActiveRecord::RecordInvalid, @product
    end
  end
end
