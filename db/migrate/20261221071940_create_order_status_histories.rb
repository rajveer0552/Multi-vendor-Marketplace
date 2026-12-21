# frozen_string_literal: true

class CreateOrderStatusHistories < ActiveRecord::Migration[7.1]
  def change
    create_table :order_status_histories do |t|
      t.references :order, null: false, foreign_key: true, index: true

      # Actor who caused the transition (nullable for system transitions)
      t.references :actor,
                   null: true,
                   foreign_key: { to_table: :users },
                   index: true

      t.string :from_status, null: false, limit: 32
      t.string :to_status,   null: false, limit: 32
      t.string :event,       null: false, limit: 64
      t.text   :note

      t.timestamps
    end

    add_index :order_status_histories, %i[order_id created_at],
              name: "index_order_status_histories_on_order_id_and_created_at"
  end
end
