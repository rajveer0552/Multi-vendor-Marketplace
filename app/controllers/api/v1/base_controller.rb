# frozen_string_literal: true

module Api
  module V1
    class BaseController < ApplicationController
      include Pundit::Authorization

      protect_from_forgery with: :exception

      rescue_from ActionController::InvalidAuthenticityToken,
                  with: :invalid_authenticity_token

      rescue_from Pundit::NotAuthorizedError,
                  with: :user_not_authorized

      rescue_from ActiveRecord::RecordNotFound,
                  with: :record_not_found

      rescue_from ActiveRecord::RecordInvalid,
                  with: :record_invalid

      rescue_from ActiveRecord::RecordNotUnique,
                  with: :record_not_unique

      rescue_from ActionController::ParameterMissing,
                  with: :parameter_missing

      rescue_from VendorProfiles::ApplicationError,
                  with: :application_error

      private

      def invalid_authenticity_token
        render json: { error: "Invalid CSRF token" },
               status: :unprocessable_content
      end

      def require_authenticated_user!
        return if user_signed_in?

        render json: { error: "Authentication required" },
               status: :unauthorized
      end

      def user_not_authorized
        render json: { error: "You are not authorized to perform this action" },
               status: :forbidden
      end

      def record_not_found
        render json: { error: "Record not found" },
               status: :not_found
      end

      def record_invalid(exception)
        render json: { errors: exception.record.errors.full_messages },
               status: :unprocessable_content
      end

      def record_not_unique
        render json: { error: "A record with these details already exists" },
               status: :conflict
      end

      def parameter_missing(exception)
        render json: { error: exception.message },
               status: :bad_request
      end

      def application_error(exception)
        render json: { error: exception.message },
               status: :unprocessable_content
      end
    end
  end
end
