# frozen_string_literal: true

class VendorProfile < ApplicationRecord
  belongs_to :user, inverse_of: :vendor_profile

  belongs_to :reviewed_by,
             class_name: "User",
             optional: true,
             inverse_of: :reviewed_vendor_profiles
  has_many :products, dependent: :restrict_with_error
  has_many :vendor_orders, dependent: :restrict_with_error

  enum :status, {
    pending: 0,
    approved: 1,
    rejected: 2
  }, validate: true

  normalizes :business_email, with: ->(email) { email.strip.downcase }
  normalizes :store_name, with: ->(name) { name.strip }

  validates :user_id, uniqueness: true

  validates :business_name, :store_name,
            presence: true,
            length: { maximum: 100 }

  validates :store_name,
            uniqueness: { case_sensitive: false }

  validates :description,
            presence: true,
            length: { maximum: 2000 }

  validates :business_email,
            presence: true,
            length: { maximum: 254 },
            format: { with: URI::MailTo::EMAIL_REGEXP }

  validates :phone_number,
            presence: true,
            format: { with: /\A\+?[0-9][0-9 ()-]{6,19}\z/ }

  validates :address,
            presence: true,
            length: { maximum: 255 }

  validates :city, :state, :country,
            presence: true,
            length: { maximum: 100 }

  validates :postal_code,
            presence: true,
            length: { maximum: 20 }

  validates :rejection_reason,
            presence: true,
            if: :rejected?

  validates :rejection_reason,
            length: { maximum: 1000 },
            allow_blank: true

  validates :reviewed_by, :reviewed_at,
            presence: true,
            unless: :pending?

  validate :reviewer_must_be_admin

  private

  def reviewer_must_be_admin
    return if reviewed_by.blank? || reviewed_by.admin?

    errors.add(:reviewed_by, "must be an admin")
  end
end
