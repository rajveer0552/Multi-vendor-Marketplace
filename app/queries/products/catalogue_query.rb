# frozen_string_literal: true

module Products
  class CatalogueQuery
    SORT_OPTIONS = {
      "newest" => { created_at: :desc, id: :desc },
      "price_asc" => { price: :asc, id: :asc },
      "price_desc" => { price: :desc, id: :desc },
      "name_asc" => { name: :asc, id: :asc },
      "name_desc" => { name: :desc, id: :desc }
    }.freeze

    MAX_PRICE = BigDecimal("9999999999.99")

    def initialize(params = {})
      @params = params
    end

    def call
      relation = Product.publicly_visible

      relation = apply_search(relation)
      relation = apply_category(relation)
      relation = apply_vendor(relation)
      relation = apply_min_price(relation)
      relation = apply_max_price(relation)
      relation = apply_availability(relation)

      relation.order(sort_order)
    end

    private

    def apply_search(relation)
      search = @params[:search].to_s.strip.first(100)

      return relation if search.blank?

      pattern = "%#{ActiveRecord::Base.sanitize_sql_like(search)}%"

      relation.where(
        "products.name ILIKE :search OR " \
        "products.description ILIKE :search OR " \
        "products.sku ILIKE :search",
        search: pattern
      )
    end

    def apply_category(relation)
      category_id = @params[:category_id]

      return relation if category_id.blank?
      return relation.none unless valid_id?(category_id)

      relation.where(category_id: category_id)
    end

    def apply_vendor(relation)
      vendor_id = @params[:vendor_id]

      return relation if vendor_id.blank?
      return relation.none unless valid_id?(vendor_id)

      relation.where(vendor_profile_id: vendor_id)
    end

    def apply_min_price(relation)
      value = @params[:min_price]

      return relation if value.blank?

      price = parse_price(value)

      return relation.none unless price

      relation.where(products: { price: price.. })
    end

    def apply_max_price(relation)
      value = @params[:max_price]

      return relation if value.blank?

      price = parse_price(value)

      return relation.none unless price

      relation.where(products: { price: ..price })
    end

    def apply_availability(relation)
      return relation unless @params[:availability] == "in_stock"

      relation.joins(:inventory).where(
        "inventories.quantity > inventories.reserved_quantity"
      )
    end

    def parse_price(value)
      return unless value.to_s.match?(/\A\d{1,10}(\.\d{1,2})?\z/)

      price = BigDecimal(value.to_s)

      price if price.between?(0, MAX_PRICE)
    end

    def valid_id?(value)
      value.to_s.match?(/\A[1-9]\d{0,18}\z/) &&
        value.to_i <= 9_223_372_036_854_775_807
    end

    def sort_order
      SORT_OPTIONS.fetch(
        @params[:sort].to_s,
        SORT_OPTIONS.fetch("newest")
      )
    end
  end
end
