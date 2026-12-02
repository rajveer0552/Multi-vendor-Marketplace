# frozen_string_literal: true

module Products
  class Save
    def initialize(product:, attributes:)
      @product = product
      @attributes = attributes
    end

    def call
      Product.transaction do
        @product.lock! if @product.persisted?

        @product.assign_attributes(@attributes)
        @product.save!
        @product
      end
    end
  end
end
