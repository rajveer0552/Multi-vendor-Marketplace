# frozen_string_literal: true

require "rails_helper"

RSpec.describe CategoryPolicy do
  let(:category) { build(:category) }
  let(:admin) { build(:user, :admin) }
  let(:customer) { build(:user) }
  let(:vendor) { build(:user, :vendor) }

  describe "#create?" do
    it "allows admins" do
      expect(described_class.new(admin, category).create?).to be(true)
    end

    it "denies customers" do
      expect(described_class.new(customer, category).create?).to be(false)
    end

    it "denies vendors" do
      expect(described_class.new(vendor, category).create?).to be(false)
    end

    it "denies guests" do
      expect(described_class.new(nil, category).create?).to be(false)
    end
  end

  describe "#update?" do
    it "allows admins" do
      expect(described_class.new(admin, category).update?).to be(true)
    end

    it "denies customers" do
      expect(described_class.new(customer, category).update?).to be(false)
    end
  end
end
