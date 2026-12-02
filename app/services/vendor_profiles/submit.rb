# frozen_string_literal: true

module VendorProfiles
  class Submit
    def initialize(user:, attributes:)
      @user = user
      @attributes = attributes
    end

    def call
      @user.with_lock do
        validate_customer!

        profile = VendorProfile.find_or_initialize_by(user: @user)

        validate_application!(profile)

        profile.assign_attributes(@attributes)

        profile.assign_attributes(
          status: :pending,
          rejection_reason: nil,
          reviewed_at: nil,
          reviewed_by: nil
        )

        profile.save!
        profile
      end
    end

    private

    def validate_customer!
      return if @user.customer?

      raise ApplicationError, "Only customers can submit vendor applications"
    end

    def validate_application!(profile)
      return if profile.new_record? || profile.rejected?

      raise ApplicationError, "A vendor application already exists"
    end
  end
end
