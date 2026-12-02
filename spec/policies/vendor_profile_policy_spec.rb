# frozen_string_literal: true

require "rails_helper"

RSpec.describe VendorProfilePolicy do
  subject(:policy) { described_class.new(user, profile) }

  let(:profile) { create(:vendor_profile) }

  context "when the user owns the application" do
    let(:user) { profile.user }

    it "allows viewing the application" do
      expect(policy.show?).to be(true)
    end

    it "allows application submission" do
      expect(policy.create?).to be(true)
    end

    it "denies approval" do
      expect(policy.approve?).to be(false)
    end

    it "denies rejection" do
      expect(policy.reject?).to be(false)
    end

    it "denies listing all applications" do
      expect(policy.index?).to be(false)
    end
  end

  context "when the user is another customer" do
    let(:user) { create(:user) }

    it "denies viewing the application" do
      expect(policy.show?).to be(false)
    end
  end

  context "when the user is a vendor" do
    let(:user) { create(:user, :vendor) }

    it "denies submitting an application" do
      expect(policy.create?).to be(false)
    end

    it "denies approval" do
      expect(policy.approve?).to be(false)
    end
  end

  context "when the user is an admin" do
    let(:user) { create(:user, :admin) }

    it "allows viewing applications" do
      expect(policy.show?).to be(true)
    end

    it "allows listing applications" do
      expect(policy.index?).to be(true)
    end

    it "allows approval" do
      expect(policy.approve?).to be(true)
    end

    it "allows rejection" do
      expect(policy.reject?).to be(true)
    end

    it "denies submitting an application" do
      expect(policy.create?).to be(false)
    end
  end

  context "when the user is unauthenticated" do
    let(:user) { nil }

    it "denies viewing applications" do
      expect(policy.show?).to be(false)
    end

    it "denies approval" do
      expect(policy.approve?).to be(false)
    end
  end
end
