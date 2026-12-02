# frozen_string_literal: true

module Api
  module V1
    module Catalogue
      class VendorsController < BaseController
        def index
          response.headers["Cache-Control"] = "no-store"

          vendors = VendorProfile.approved
                                 .where(id: public_vendor_ids)
                                 .order(:store_name)

          render json: {
            vendors: vendors.as_json(
              only: %i[id store_name]
            )
          }
        end

        private

        def public_vendor_ids
          Product.publicly_visible.select(:vendor_profile_id)
        end
      end
    end
  end
end
