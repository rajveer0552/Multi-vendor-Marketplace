# frozen_string_literal: true

class Address < ApplicationRecord
  belongs_to :user

  VALID_PHONE_REGEX = /\A(\+91)?[6-9]\d{9}\z/
  VALID_POSTAL_CODE_REGEX = /\A[0-9]{6}\z/
  SUPPORTED_COUNTRIES = %w[IN].freeze

  validates :full_name,
            presence: true,
            length: { maximum: 100 }

  validates :phone,
            presence: true,
            length: { maximum: 15 },
            format: { with: VALID_PHONE_REGEX, message: "must be a valid Indian mobile number" }

  validates :address_line_1,
            presence: true,
            length: { maximum: 255 }

  validates :address_line_2,
            length: { maximum: 255 },
            allow_blank: true

  validates :city,
            presence: true,
            length: { maximum: 100 }

  validates :state,
            presence: true,
            length: { maximum: 100 }

  validates :postal_code,
            presence: true,
            length: { maximum: 10 },
            format: { with: VALID_POSTAL_CODE_REGEX, message: "must be a 6-digit Indian PIN code" }

  validates :country,
            presence: true,
            inclusion: { in: SUPPORTED_COUNTRIES, message: "is not supported" }

  validates :default_shipping, inclusion: { in: [true, false] }
  validates :default_billing,  inclusion: { in: [true, false] }

  # Scopes
  scope :for_user, ->(user) { where(user: user) }
  scope :default_shipping_for, ->(user) { where(user: user, default_shipping: true).first }
  scope :default_billing_for,  ->(user) { where(user: user, default_billing: true).first }
  scope :ordered,              -> { order(:created_at) }

  # Set both defaults when this is the first address for the user.
  # Wrapped in a transaction; callers may also wrap the outer create in a transaction.
  def set_as_first_address_defaults!
    return unless user.addresses.where.not(id: id).none?

    self.default_shipping = true
    self.default_billing  = true
    save!
  end

  # Promote another address when this default is deleted.
  # Must be called before destroy so the record still exists.
  # We clear our own default flags first so the unique index is freed,
  # then set the same flags on the backup address.
  def promote_other_defaults!
    return unless default_shipping || default_billing

    other = user.addresses.where.not(id: id).order(:created_at).first
    return unless other

    promote_shipping = default_shipping
    promote_billing  = default_billing

    # Release our own flags first (before the row is deleted) so the
    # partial unique indexes are freed before we set them on `other`.
    update_columns(default_shipping: false, default_billing: false)

    other.update_columns(
      default_shipping: other.default_shipping || promote_shipping,
      default_billing: other.default_billing || promote_billing
    )
  end
end
