# frozen_string_literal: true

module VendorProfiles
  class Reject
    def initialize(vendor_profile:, admin:, reason:)
      @vendor_profile = vendor_profile
      @admin = admin
      @reason = reason.to_s.strip
    end

    def call
      validate_admin!
      validate_reason!

      user = @vendor_profile.user

      user.with_lock do
        @vendor_profile.lock!

        validate_application!(user)

        @vendor_profile.update!(
          status: :rejected,
          rejection_reason: @reason,
          reviewed_by: @admin,
          reviewed_at: Time.current
        )

        @vendor_profile
      end
    end

    private

    def validate_admin!
      return if @admin&.admin?

      raise ApplicationError, "Only admins can reject vendor applications"
    end

    def validate_reason!
      return if @reason.present?

      raise ApplicationError, "Rejection reason is required"
    end

    def validate_application!(user)
      raise ApplicationError, "Only pending applications can be rejected" unless @vendor_profile.pending?

      return if user.customer?

      raise ApplicationError, "Applicant must be a customer"
    end
  end
end
