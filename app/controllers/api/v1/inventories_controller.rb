# frozen_string_literal: true

module Api
  module V1
    class InventoriesController < BaseController
      before_action :require_authenticated_user!
      before_action :disable_caching
      before_action :set_inventory, except: :index

      after_action :verify_authorized
      after_action :verify_policy_scoped, only: :index

      def index
        authorize Inventory

        pagination = Pagination.new(
          filtered_inventories.order(id: :desc),
          page: params[:page]
        )

        render json: {
          inventories: pagination.records.map do |inventory|
            serialize(inventory)
          end,
          pagination: pagination.metadata
        }
      end

      def show
        authorize @inventory

        render json: {
          inventory: serialize(@inventory)
        }
      end

      def adjust
        authorize @inventory, :adjust?

        ::Inventories::AdjustStock.new(
          inventory: @inventory,
          actor: current_user,
          attributes: adjustment_params
        ).call

        render_inventory("Stock updated successfully")
      end

      def update
        authorize @inventory

        ::Inventories::UpdateThreshold.new(
          inventory: @inventory,
          threshold: inventory_params[:low_stock_threshold]
        ).call

        render_inventory("Low-stock threshold updated successfully")
      end

      def movements
        authorize @inventory, :movements?

        pagination = Pagination.new(
          @inventory.inventory_movements
                    .includes(:performed_by)
                    .order(created_at: :desc, id: :desc),
          page: params[:page]
        )

        render json: {
          movements: pagination.records.map do |movement|
            InventoryMovementSerializer.new(movement).as_json
          end,
          pagination: pagination.metadata
        }
      end

      private

      def set_inventory
        @inventory = Inventory.find(params[:id])
      end

      def filtered_inventories
        relation = policy_scope(Inventory).includes(
          product: :vendor_profile
        )

        case params[:stock_status]
        when "in_stock"
          relation.in_stock
        when "low_stock"
          relation.low_stock
        when "out_of_stock"
          relation.out_of_stock
        else
          relation
        end
      end

      def adjustment_params
        params.require(:adjustment).permit(
          :movement_type,
          :quantity,
          :reason
        )
      end

      def inventory_params
        params.require(:inventory).permit(
          :low_stock_threshold
        )
      end

      def serialize(inventory)
        InventorySerializer.new(inventory).as_json
      end

      def render_inventory(message)
        render json: {
          message: message,
          inventory: serialize(@inventory)
        }
      end

      def disable_caching
        response.headers["Cache-Control"] = "no-store"
      end
    end
  end
end
