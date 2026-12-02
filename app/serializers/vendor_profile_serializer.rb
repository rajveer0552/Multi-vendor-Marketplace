# frozen_string_literal: true

class VendorProfileSerializer
  PROFILE_ATTRIBUTES = %i[
    id
    user_id
    business_name
    store_name
    description
    business_email
    phone_number
    address
    city
    state
    country
    postal_code
    status
    rejection_reason
    reviewed_at
    reviewed_by_id
    created_at
    updated_at
  ].freeze

  def initialize(vendor_profile)
    @vendor_profile = vendor_profile
  end

  def as_json(*)
    @vendor_profile.as_json(
      only: PROFILE_ATTRIBUTES
    ).merge(
      applicant: applicant_details
    )
  end

  private

  def applicant_details
    @vendor_profile.user.as_json(
      only: %i[id first_name last_name email role]
    )
  end
end
