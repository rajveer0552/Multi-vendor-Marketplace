# frozen_string_literal: true

module Inventories
  class UpdateThreshold
    def initialize(inventory:, threshold:)
      @inventory = inventory
      @threshold = threshold
    end

    def call
      @inventory.with_lock do
        validate_threshold!

        @inventory.update!(
          low_stock_threshold: @threshold.to_i
        )

        @inventory
      end
    end

    private

    def validate_threshold!
      value = @threshold.to_s

      return if value.match?(/\A\d+\z/) &&
                value.to_i <= Inventory::MAX_QUANTITY

      @inventory.errors.add(
        :low_stock_threshold,
        "must be a non-negative integer"
      )

      raise ActiveRecord::RecordInvalid, @inventory
    end
  end
end
