require "rails_helper"

RSpec.describe RvListing, type: :model do
  subject { build(:rv_listing) }

  describe "associations" do
    it { is_expected.to belong_to(:user) }
    it { is_expected.to have_many(:bookings).dependent(:destroy) }
    it { is_expected.to have_many(:messages).dependent(:destroy) }
  end

  describe "validations" do
    it { is_expected.to validate_presence_of(:title) }
    it { is_expected.to validate_presence_of(:description) }
    it { is_expected.to validate_presence_of(:location) }
    it { is_expected.to validate_presence_of(:price_per_day) }
    it { is_expected.to validate_numericality_of(:price_per_day).is_greater_than(0) }

    it "is invalid with a negative price" do
      subject.price_per_day = -10
      expect(subject).not_to be_valid
    end

    it "is invalid with a zero price" do
      subject.price_per_day = 0
      expect(subject).not_to be_valid
    end

    it "is valid with all attributes present" do
      expect(subject).to be_valid
    end
  end
end
