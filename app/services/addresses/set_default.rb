# frozen_string_literal: true

module Addresses
  # Atomically sets an address as the default shipping or billing address
  # for a user, clearing the previous default within a transaction.
  #
  # Usage:
  #   Addresses::SetDefault.call(address: address, type: :shipping)
  #   Addresses::SetDefault.call(address: address, type: :billing)
  class SetDefault
    VALID_TYPES = %i[shipping billing].freeze

    def self.call(address:, type:)
      new(address: address, type: type).call
    end

    def initialize(address:, type:)
      @address = address
      @type    = type.to_sym
    end

    def call
      validate_type!

      Address.transaction do
        clear_existing_default!
        set_new_default!
      end

      @address
    end

    private

    def validate_type!
      return if VALID_TYPES.include?(@type)

      raise ArgumentError, "type must be one of: #{VALID_TYPES.join(', ')}"
    end

    def column
      @column ||= :"default_#{@type}"
    end

    def clear_existing_default!
      @address.user
              .addresses
              .where(column => true)
              .where.not(id: @address.id)
              .update_all(column => false)
    end

    def set_new_default!
      @address.update!(column => true)
    end
  end
end
