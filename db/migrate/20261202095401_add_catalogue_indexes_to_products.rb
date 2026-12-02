# frozen_string_literal: true

class AddCatalogueIndexesToProducts < ActiveRecord::Migration[7.1]
  def change
    add_index :products, %i[status price]
    add_index :products, %i[status created_at]
    add_index :products, %i[status name]
  end
end