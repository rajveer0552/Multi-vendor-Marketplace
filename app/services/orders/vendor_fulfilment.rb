# frozen_string_literal: true

module Orders
  # Handles vendor fulfilment transitions on VendorOrder.
  # Also aggregates parent Order status after each vendor transition.
  class VendorFulfilment
    ALLOWED_TRANSITIONS = {
      "pending" => %w[processing cancelled],
      "processing" => %w[shipped cancelled],
      "shipped" => %w[delivered],
      "delivered" => [],
      "cancelled" => []
    }.freeze

    Result = Data.define(:vendor_order, :errors) do
      def success?
        errors.empty?
      end
    end

    def self.call(vendor_order:, to_status:, tracking_number: nil, carrier: nil, actor: nil)
      new(vendor_order:, to_status:, tracking_number:, carrier:, actor:).call
    end

    def initialize(vendor_order:, to_status:, tracking_number:, carrier:, actor:)
      @vendor_order     = vendor_order
      @to_status        = to_status.to_s
      @tracking_number  = tracking_number
      @carrier          = carrier
      @actor            = actor
    end

    def call
      unless valid_transition?
        return Result.new(
          vendor_order: @vendor_order,
          errors: ["Cannot transition from #{@vendor_order.fulfilment_status} to #{@to_status}"]
        )
      end

      ActiveRecord::Base.transaction do
        attrs = { fulfilment_status: @to_status }
        attrs[:tracking_number] = @tracking_number if @tracking_number.present?
        attrs[:carrier]         = @carrier if @carrier.present?
        attrs[:shipped_at]      = Time.current       if @to_status == "shipped"
        attrs[:delivered_at]    = Time.current       if @to_status == "delivered"

        @vendor_order.update!(attrs)

        aggregate_parent_order_status!
      end

      Result.new(vendor_order: @vendor_order.reload, errors: [])
    rescue ActiveRecord::RecordInvalid => e
      Result.new(vendor_order: @vendor_order, errors: [e.message])
    end

    private

    def valid_transition?
      ALLOWED_TRANSITIONS.fetch(@vendor_order.fulfilment_status, []).include?(@to_status)
    end

    def aggregate_parent_order_status!
      order = @vendor_order.order
      statuses = order.vendor_orders.reload.map(&:fulfilment_status)

      new_order_status =
        if statuses.all? { |s| s == "delivered" }
          "delivered"
        elsif statuses.all? { |s| s == "shipped" }
          "shipped"
        elsif statuses.any? { |s| s == "shipped" }
          "partially_shipped"
        elsif statuses.any? { |s| s == "processing" }
          "processing"
        else
          return # stay as confirmed/processing
        end

      order.update!(order_status: new_order_status)

      OrderStatusHistory.create!(
        order: order,
        actor: @actor,
        from_status: order.order_status_before_last_save || order.order_status,
        to_status: new_order_status,
        event: "vendor_fulfilment_aggregated"
      )
    end
  end
end
