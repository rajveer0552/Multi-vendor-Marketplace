# frozen_string_literal: true

module Api
  module V1
    module Catalogue
      class CategoriesController < BaseController
        def index
          response.headers["Cache-Control"] = "no-store"

          categories = Category.active.order(:name)

          render json: {
            categories: categories.as_json(
              only: %i[id name description]
            )
          }
        end
      end
    end
  end
end
