# frozen_string_literal: true

class CreatePaymentAttempts < ActiveRecord::Migration[7.1]
  def change
    create_table :payment_attempts do |t|
      t.references :payment, null: false, foreign_key: true, index: true

      t.string  :provider_reference, limit: 100
      t.decimal :amount,   precision: 12, scale: 2, null: false
      t.string  :currency, limit: 3,  null: false, default: "INR"

      # 0=pending 1=processing 2=succeeded 3=failed 4=cancelled
      t.integer :status, null: false, default: 0

      t.string  :failure_code,    limit: 100
      t.string  :failure_message, limit: 500

      t.jsonb :provider_metadata, default: {}

      t.datetime :attempted_at, null: false

      t.timestamps
    end

    add_index :payment_attempts, :status,
              name: "index_payment_attempts_on_status"

    add_check_constraint :payment_attempts,
                         "amount > 0",
                         name: "payment_attempts_positive_amount"

    add_check_constraint :payment_attempts,
                         "status IN (0, 1, 2, 3, 4)",
                         name: "payment_attempts_valid_status"
  end
end
