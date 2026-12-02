# frozen_string_literal: true

module Carts
  class FindOrCreate
    def initialize(user:)
      @user = user
    end

    def call
      @user.with_lock do
        @user.cart || @user.create_cart!
      end
    end
  end
end
