# frozen_string_literal: true

module Api
  module V1
    class AddressesController < BaseController
      before_action :require_authenticated_user!
      before_action :set_address, only: %i[show update destroy
                                           set_default_shipping
                                           set_default_billing]

      # GET /api/v1/addresses
      def index
        authorize Address, :index?

        addresses = policy_scope(Address).ordered

        render json: { addresses: addresses.map { |a| AddressSerializer.new(a).as_json } },
               status: :ok
      end

      # GET /api/v1/addresses/:id
      def show
        authorize @address, :show?

        render json: { address: AddressSerializer.new(@address).as_json },
               status: :ok
      end

      # POST /api/v1/addresses
      def create
        authorize Address, :create?

        address = current_user.addresses.build(address_params)

        Address.transaction do
          address.save!
          address.set_as_first_address_defaults!
        end

        render json: { address: AddressSerializer.new(address).as_json },
               status: :created
      end

      # PATCH /api/v1/addresses/:id
      def update
        authorize @address, :update?

        @address.update!(address_params)

        render json: { address: AddressSerializer.new(@address).as_json },
               status: :ok
      end

      # DELETE /api/v1/addresses/:id
      def destroy
        authorize @address, :destroy?

        Address.transaction do
          @address.promote_other_defaults!
          @address.destroy!
        end

        head :no_content
      end

      # PATCH /api/v1/addresses/:id/set_default_shipping
      def set_default_shipping
        authorize @address, :set_default_shipping?

        Addresses::SetDefault.call(address: @address, type: :shipping)

        render json: { address: AddressSerializer.new(@address.reload).as_json },
               status: :ok
      end

      # PATCH /api/v1/addresses/:id/set_default_billing
      def set_default_billing
        authorize @address, :set_default_billing?

        Addresses::SetDefault.call(address: @address, type: :billing)

        render json: { address: AddressSerializer.new(@address.reload).as_json },
               status: :ok
      end

      private

      def set_address
        @address = Address.find(params[:id])
      end

      def address_params
        params.require(:address).permit(
          :full_name,
          :phone,
          :address_line_1,
          :address_line_2,
          :city,
          :state,
          :postal_code,
          :country
        )
      end
    end
  end
end
