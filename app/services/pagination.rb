# frozen_string_literal: true

class Pagination
  DEFAULT_PER_PAGE = 20
  MAX_PAGE = 10_000

  attr_reader :page, :per_page, :total_count

  def initialize(relation, page:, per_page: DEFAULT_PER_PAGE)
    @relation = relation
    @page = page.to_i.clamp(1, MAX_PAGE)
    @per_page = per_page.to_i.clamp(1, 100)
    @total_count = relation.count
  end

  def records
    @relation.limit(per_page)
             .offset((page - 1) * per_page)
  end

  def metadata
    {
      page: page,
      per_page: per_page,
      total_count: total_count,
      total_pages: (total_count.to_f / per_page).ceil
    }
  end
end
