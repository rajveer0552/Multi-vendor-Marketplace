# frozen_string_literal: true

class CategorySerializer
  ATTRIBUTES = %i[
    id
    name
    description
    active
    created_at
    updated_at
  ].freeze

  def initialize(category)
    @category = category
  end

  def as_json(*)
    @category.as_json(only: ATTRIBUTES)
  end
end
