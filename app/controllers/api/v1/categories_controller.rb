# frozen_string_literal: true

module Api
  module V1
    class CategoriesController < BaseController
      before_action :require_authenticated_user!
      before_action :disable_caching

      after_action :verify_authorized
      after_action :verify_policy_scoped, only: :index

      def index
        authorize Category

        categories = policy_scope(Category).order(:name)
        pagination = Pagination.new(categories, page: params[:page])

        render json: {
          categories: pagination.records.map { |category| serialize(category) },
          pagination: pagination.metadata
        }
      end

      def show
        category = Category.find(params[:id])
        authorize category

        render json: { category: serialize(category) }
      end

      private

      def serialize(category)
        CategorySerializer.new(category).as_json
      end

      def disable_caching
        response.headers["Cache-Control"] = "no-store"
      end
    end
  end
end
