# frozen_string_literal: true

class User < ApplicationRecord
  devise :database_authenticatable, :registerable,
         :recoverable, :rememberable, :validatable

  enum :role, {
    customer: 0,
    vendor: 1,
    admin: 2
  }, validate: true

  has_one :cart, dependent: :destroy
  has_many :addresses, dependent: :destroy
  has_many :orders, foreign_key: :customer_id, inverse_of: :customer, dependent: :restrict_with_error
  has_one :vendor_profile,
          dependent: :restrict_with_error,
          inverse_of: :user

  has_many :reviewed_vendor_profiles,
           class_name: "VendorProfile",
           foreign_key: :reviewed_by_id,
           dependent: :restrict_with_error,
           inverse_of: :reviewed_by

  has_many :inventory_movements,
           foreign_key: :performed_by_id,
           inverse_of: :performed_by,
           dependent: :restrict_with_error

  validates :first_name, :last_name,
            presence: true,
            length: { maximum: 50 }

  def full_name
    "#{first_name} #{last_name}"
  end

  def approved_vendor?
    vendor? && vendor_profile&.approved? == true
  end
end
