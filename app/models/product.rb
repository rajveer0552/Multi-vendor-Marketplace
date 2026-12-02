# frozen_string_literal: true

class Product < ApplicationRecord
  MAX_IMAGES = 5
  MAX_IMAGE_SIZE = 5.megabytes

  ALLOWED_IMAGE_TYPES = %w[
    image/jpeg
    image/png
    image/webp
  ].freeze

  belongs_to :vendor_profile
  belongs_to :category

  has_many :cart_items, dependent: :destroy
  has_one :inventory,
          dependent: :restrict_with_error

  has_many_attached :images

  enum :status,
       {
         draft: 0,
         active: 1,
         inactive: 2
       },
       validate: true

  normalizes :name, with: ->(name) { name.strip }
  normalizes :sku, with: ->(sku) { sku.strip.upcase }

  validates :name,
            presence: true,
            length: { maximum: 150 }

  validates :sku,
            presence: true,
            length: { maximum: 50 },
            format: { with: /\A[A-Z0-9_-]+\z/ },
            uniqueness: { scope: :vendor_profile_id }

  validates :description,
            presence: true,
            length: { maximum: 5000 }

  validates :price,
            presence: true,
            numericality: {
              greater_than: 0,
              less_than_or_equal_to: 9_999_999_999.99
            }

  validates :currency,
            inclusion: { in: %w[INR] }

  validate :approved_vendor
  validate :active_category, if: :active?
  validate :validate_images

  after_create :create_inventory!

  scope :publicly_visible, lambda {
    active
      .joins(:category, :vendor_profile)
      .where(categories: { active: true })
      .where(vendor_profiles: { status: :approved })
  }

  private

  def approved_vendor
    return if vendor_profile&.approved?

    errors.add(:vendor_profile, "must be approved")
  end

  def active_category
    return if category&.active?

    errors.add(:category, "must be active")
  end

  def validate_images
    if images.size > MAX_IMAGES
      errors.add(
        :images,
        "cannot exceed #{MAX_IMAGES} images"
      )
    end

    images.each { |image| validate_image(image) }
  end

  def validate_image(image)
    errors.add(:images, "must be JPEG, PNG or WebP") unless ALLOWED_IMAGE_TYPES.include?(image.content_type)

    return if image.byte_size <= MAX_IMAGE_SIZE

    errors.add(
      :images,
      "must be smaller than or equal to 5 MB"
    )
  end
end
