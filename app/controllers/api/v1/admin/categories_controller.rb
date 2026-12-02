# frozen_string_literal: true

module Api
  module V1
    module Admin
      class CategoriesController < BaseController
        before_action :require_authenticated_user!
        before_action :disable_caching

        after_action :verify_authorized

        def create
          category = Category.new(category_params)
          authorize category

          category.save!

          render json: {
            message: "Category created successfully",
            category: serialize(category)
          }, status: :created
        end

        def update
          category = Category.find(params[:id])
          authorize category

          category.update!(category_params)

          render json: {
            message: "Category updated successfully",
            category: serialize(category)
          }
        end

        private

        def category_params
          params.require(:category).permit(
            :name,
            :description,
            :active
          )
        end

        def serialize(category)
          CategorySerializer.new(category).as_json
        end

        def disable_caching
          response.headers["Cache-Control"] = "no-store"
        end
      end
    end
  end
end
