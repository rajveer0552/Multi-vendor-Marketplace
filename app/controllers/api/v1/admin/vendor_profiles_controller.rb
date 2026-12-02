# frozen_string_literal: true

module Api
  module V1
    module Admin
      class VendorProfilesController < BaseController
        PER_PAGE = 20

        before_action :require_authenticated_user!
        before_action :disable_caching
        before_action :authorize_admin!
        before_action :set_vendor_profile, only: %i[show approve reject]

        after_action :verify_authorized
        after_action :verify_policy_scoped, only: :index

        def index
          profiles = filter_profiles(policy_scope(VendorProfile))
          page = [params[:page].to_i, 1].max
          total_count = profiles.count

          render json: {
            vendor_profiles: paginated_profiles(profiles, page).map { |profile| serialize(profile) },
            pagination: pagination_details(page, total_count)
          }, status: :ok
        end

        def show
          authorize @vendor_profile

          render json: {
            vendor_profile: serialize(@vendor_profile)
          }, status: :ok
        end

        def approve
          authorize @vendor_profile, :approve?

          profile = VendorProfiles::Approve.new(
            vendor_profile: @vendor_profile,
            admin: current_user
          ).call

          render json: {
            message: "Vendor application approved successfully",
            vendor_profile: serialize(profile)
          }, status: :ok
        end

        def reject
          authorize @vendor_profile, :reject?

          profile = VendorProfiles::Reject.new(
            vendor_profile: @vendor_profile,
            admin: current_user,
            reason: params[:rejection_reason]
          ).call

          render json: {
            message: "Vendor application rejected successfully",
            vendor_profile: serialize(profile)
          }, status: :ok
        end

        private

        def paginated_profiles(profiles, page)
          profiles.includes(:user)
                  .order(created_at: :desc, id: :desc)
                  .limit(PER_PAGE)
                  .offset((page - 1) * PER_PAGE)
        end

        def pagination_details(page, total_count)
          {
            page: page,
            per_page: PER_PAGE,
            total_count: total_count,
            total_pages: (total_count.to_f / PER_PAGE).ceil
          }
        end

        def authorize_admin!
          authorize VendorProfile, :index?
        end

        def set_vendor_profile
          @vendor_profile = VendorProfile.includes(:user).find(params[:id])
        end

        def filter_profiles(profiles)
          status = params[:status].to_s

          return profiles if status.blank?

          unless VendorProfile.statuses.key?(status)
            raise VendorProfiles::ApplicationError, "Invalid application status"
          end

          profiles.where(status: status)
        end

        def serialize(profile)
          VendorProfileSerializer.new(profile).as_json
        end

        def disable_caching
          response.headers["Cache-Control"] = "no-store"
        end
      end
    end
  end
end
