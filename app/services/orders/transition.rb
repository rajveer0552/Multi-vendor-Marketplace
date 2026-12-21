# frozen_string_literal: true

module Orders
  # Applies a state transition to an Order, records history, and
  # triggers side effects (stock release on cancel/expire).
  class Transition
    # Valid transitions: { from_status => [allowed_to_statuses] }
    ALLOWED_TRANSITIONS = {
      "pending_payment" => %w[confirmed cancelled expired],
      "confirmed" => %w[processing cancelled],
      "processing" => %w[partially_shipped shipped cancelled],
      "partially_shipped" => %w[shipped delivered],
      "shipped" => %w[delivered],
      "delivered" => [],
      "cancelled" => [],
      "expired" => []
    }.freeze

    Result = Data.define(:order, :errors) do
      def success?
        errors.empty?
      end
    end

    def self.call(order:, to_status:, actor: nil, event: nil, note: nil)
      new(order:, to_status:, actor:, event:, note:).call
    end

    def initialize(order:, to_status:, actor:, event:, note:)
      @order      = order
      @to_status  = to_status.to_s
      @actor      = actor
      @event      = event || "#{@order.order_status}_to_#{to_status}"
      @note       = note
    end

    def call
      unless valid_transition?
        return Result.new(
          order: @order,
          errors: ["Cannot transition from #{@order.order_status} to #{@to_status}"]
        )
      end

      ActiveRecord::Base.transaction do
        from_status = @order.order_status

        @order.update!(order_status: @to_status)

        OrderStatusHistory.create!(
          order: @order,
          actor: @actor,
          from_status: from_status,
          to_status: @to_status,
          event: @event,
          note: @note
        )

        handle_side_effects!(from_status)
      end

      Result.new(order: @order.reload, errors: [])
    rescue ActiveRecord::RecordInvalid => e
      Result.new(order: @order, errors: [e.message])
    end

    private

    def valid_transition?
      ALLOWED_TRANSITIONS.fetch(@order.order_status, []).include?(@to_status)
    end

    def handle_side_effects!(_from_status)
      return unless %w[cancelled expired].include?(@to_status)

      # Release all reserved inventory
      InventoryReservations::Release.call(
        order_items: @order.order_items.includes(:inventory_reservation)
      )

      # Cancel all vendor suborders
      @order.vendor_orders.each do |vo|
        vo.update!(fulfilment_status: :cancelled) unless vo.cancelled?
      end
    end
  end
end
