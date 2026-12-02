# frozen_string_literal: true

class Category < ApplicationRecord
  has_many :products, dependent: :restrict_with_error

  normalizes :name, with: ->(name) { name.strip }

  validates :name,
            presence: true,
            uniqueness: { case_sensitive: false },
            length: { maximum: 100 }

  validates :description,
            length: { maximum: 1000 }

  validates :active, inclusion: { in: [true, false] }

  scope :active, -> { where(active: true) }
end
