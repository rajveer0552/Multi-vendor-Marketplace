# frozen_string_literal: true

class CreateStripeEvents < ActiveRecord::Migration[7.1]
  def change
    create_table :stripe_events do |t|
      # Stripe event ID — unique constraint prevents duplicate processing
      t.string :stripe_event_id, null: false, limit: 100
      t.string :event_type,      null: false, limit: 100

      # 0=pending 1=processed 2=failed 3=ignored
      t.integer :status, null: false, default: 0

      # Safe snapshot of the event payload (no card details)
      t.jsonb :payload, default: {}

      t.text :error_message

      t.timestamps
    end

    add_index :stripe_events, :stripe_event_id,
              unique: true,
              name: "index_stripe_events_on_stripe_event_id"

    add_index :stripe_events, :event_type,
              name: "index_stripe_events_on_event_type"

    add_index :stripe_events, :status,
              name: "index_stripe_events_on_status"

    add_check_constraint :stripe_events,
                         "status IN (0, 1, 2, 3)",
                         name: "stripe_events_valid_status"
  end
end
