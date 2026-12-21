# frozen_string_literal: true

class CreatePayments < ActiveRecord::Migration[7.1]
  def change
    create_table :payments do |t|
      t.references :order, null: false, foreign_key: true, index: { unique: true }

      # Provider-agnostic reference (e.g. Stripe PaymentIntent ID)
      t.string :provider_reference, limit: 100

      t.decimal :amount,   precision: 12, scale: 2, null: false
      t.string  :currency, limit: 3,  null: false, default: "INR"

      # 0=pending 1=processing 2=succeeded 3=failed 4=cancelled
      t.integer :status, null: false, default: 0

      t.string  :provider,  limit: 50, null: false, default: "stripe"
      t.string  :idempotency_key, limit: 64

      # Safe provider metadata snapshot (no card details)
      t.jsonb   :provider_metadata, default: {}

      t.datetime :succeeded_at
      t.datetime :failed_at

      t.timestamps
    end

    add_index :payments, :provider_reference,
              unique: true,
              where: "provider_reference IS NOT NULL",
              name: "index_payments_on_provider_reference"

    add_index :payments, :idempotency_key,
              unique: true,
              where: "idempotency_key IS NOT NULL",
              name: "index_payments_on_idempotency_key"

    add_index :payments, :status,
              name: "index_payments_on_status"

    add_check_constraint :payments,
                         "amount > 0",
                         name: "payments_positive_amount"

    add_check_constraint :payments,
                         "currency = 'INR'",
                         name: "payments_valid_currency"

    add_check_constraint :payments,
                         "status IN (0, 1, 2, 3, 4)",
                         name: "payments_valid_status"
  end
end
