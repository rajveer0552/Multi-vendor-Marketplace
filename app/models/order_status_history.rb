# frozen_string_literal: true

class OrderStatusHistory < ApplicationRecord
  belongs_to :order
  belongs_to :actor, class_name: "User", optional: true

  validates :from_status, :to_status, :event, presence: true

  scope :chronological, -> { order(:created_at) }
end
