# frozen_string_literal: true

module Api
  module V1
    class VendorProfilesController < BaseController
      before_action :require_authenticated_user!
      before_action :disable_caching

      after_action :verify_authorized

      def show
        profile = current_user.vendor_profile

        authorize(profile || VendorProfile.new(user: current_user), :show?)

        render json: {
          vendor_profile: profile && VendorProfileSerializer.new(profile).as_json
        }, status: :ok
      end

      def create
        authorize VendorProfile, :create?

        profile = VendorProfiles::Submit.new(
          user: current_user,
          attributes: vendor_profile_params
        ).call

        render json: {
          message: "Vendor application submitted successfully",
          vendor_profile: VendorProfileSerializer.new(profile).as_json
        }, status: :created
      end

      private

      def vendor_profile_params
        params.require(:vendor_profile).permit(
          :business_name,
          :store_name,
          :description,
          :business_email,
          :phone_number,
          :address,
          :city,
          :state,
          :country,
          :postal_code
        )
      end

      def disable_caching
        response.headers["Cache-Control"] = "no-store"
      end
    end
  end
end
