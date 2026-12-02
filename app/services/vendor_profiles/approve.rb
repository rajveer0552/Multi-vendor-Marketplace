# frozen_string_literal: true

module VendorProfiles
  class Approve
    def initialize(vendor_profile:, admin:)
      @vendor_profile = vendor_profile
      @admin = admin
    end

    def call
      validate_admin!

      user = @vendor_profile.user

      user.with_lock do
        @vendor_profile.lock!

        validate_application!(user)

        @vendor_profile.update!(
          status: :approved,
          reviewed_by: @admin,
          reviewed_at: Time.current,
          rejection_reason: nil
        )

        user.update!(role: :vendor)

        @vendor_profile
      end
    end

    private

    def validate_admin!
      return if @admin&.admin?

      raise ApplicationError, "Only admins can approve vendor applications"
    end

    def validate_application!(user)
      raise ApplicationError, "Only pending applications can be approved" unless @vendor_profile.pending?

      return if user.customer?

      raise ApplicationError, "Applicant must be a customer"
    end
  end
end
