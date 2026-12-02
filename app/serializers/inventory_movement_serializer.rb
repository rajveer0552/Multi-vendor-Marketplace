# frozen_string_literal: true

class InventoryMovementSerializer
  ATTRIBUTES = %i[
    id
    inventory_id
    movement_type
    quantity
    quantity_before
    quantity_after
    reason
    created_at
  ].freeze

  def initialize(movement)
    @movement = movement
  end

  def as_json(*)
    @movement.as_json(only: ATTRIBUTES).merge(
      performed_by: {
        id: @movement.performed_by.id,
        name: @movement.performed_by.full_name
      }
    )
  end
end
