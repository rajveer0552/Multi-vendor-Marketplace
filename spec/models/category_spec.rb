# frozen_string_literal: true

require "rails_helper"

RSpec.describe Category do
  subject(:category) { build(:category) }

  describe "associations" do
    it { is_expected.to have_many(:products).dependent(:restrict_with_error) }
  end

  describe "validations" do
    it { is_expected.to validate_presence_of(:name) }
    it { is_expected.to validate_length_of(:name).is_at_most(100) }
    it { is_expected.to validate_length_of(:description).is_at_most(1000) }

    it "is valid with valid attributes" do
      expect(category).to be_valid
    end

    it "rejects duplicate category names regardless of case" do
      create(:category, name: "Clothing")
      category.name = "clothing"

      expect(category).not_to be_valid
    end

    it "removes surrounding whitespace from the name" do
      category.name = "  Clothing  "

      expect(category.name).to eq("Clothing")
    end
  end

  describe ".active" do
    it "returns only active categories" do
      active_category = create(:category)
      inactive_category = create(:category, :inactive)

      expect(described_class.active).to include(active_category)
      expect(described_class.active).not_to include(inactive_category)
    end
  end
end
