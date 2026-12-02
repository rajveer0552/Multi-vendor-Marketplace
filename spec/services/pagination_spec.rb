# frozen_string_literal: true

require "rails_helper"

RSpec.describe Pagination do
  before do
    create_list(:category, 3)
  end

  it "limits records to the requested page size" do
    pagination = described_class.new(Category.all, page: 1, per_page: 2)

    expect(pagination.records.size).to eq(2)
  end

  it "returns correct pagination metadata" do
    pagination = described_class.new(Category.all, page: 1, per_page: 2)

    expect(pagination.metadata).to eq(
      page: 1,
      per_page: 2,
      total_count: 3,
      total_pages: 2
    )
  end

  it "returns remaining records on the second page" do
    pagination = described_class.new(Category.order(:id), page: 2, per_page: 2)

    expect(pagination.records.size).to eq(1)
  end

  it "normalizes invalid page numbers" do
    pagination = described_class.new(Category.all, page: -1)

    expect(pagination.page).to eq(1)
  end
end
