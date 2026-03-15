require "rails_helper"

RSpec.describe Booking, type: :model do
  let(:owner) { create(:user) }
  let(:hirer) { create(:user) }
  let(:listing) { create(:rv_listing, user: owner) }

  subject { build(:booking, user: hirer, rv_listing: listing) }

  describe "associations" do
    it { is_expected.to belong_to(:user) }
    it { is_expected.to belong_to(:rv_listing) }
  end

  describe "validations" do
    it { is_expected.to validate_presence_of(:start_date) }
    it { is_expected.to validate_presence_of(:end_date) }
    it { is_expected.to validate_inclusion_of(:status).in_array(Booking::STATUSES) }

    it "is valid with valid attributes" do
      expect(subject).to be_valid
    end

    it "defaults status to pending" do
      booking = Booking.new
      expect(booking.status).to eq("pending")
    end
  end

  describe "end_date_after_start_date" do
    it "is invalid when end_date is before start_date" do
      subject.start_date = 2.weeks.from_now
      subject.end_date = 1.week.from_now
      expect(subject).not_to be_valid
      expect(subject.errors[:end_date]).to include("must be after start date")
    end

    it "is invalid when end_date equals start_date" do
      subject.start_date = 1.week.from_now
      subject.end_date = 1.week.from_now
      expect(subject).not_to be_valid
      expect(subject.errors[:end_date]).to include("must be after start date")
    end
  end

  describe "hirer_is_not_owner" do
    it "is invalid when the hirer is the listing owner" do
      subject.user = owner
      expect(subject).not_to be_valid
      expect(subject.errors[:user]).to include("cannot book their own listing")
    end

    it "is valid when the hirer is not the owner" do
      subject.user = hirer
      expect(subject).to be_valid
    end
  end

  describe "no_overlapping_confirmed_bookings" do
    let!(:confirmed_booking) do
      create(:booking, :confirmed,
        rv_listing: listing,
        user: hirer,
        start_date: 1.week.from_now,
        end_date: 2.weeks.from_now
      )
    end

    it "is invalid when overlapping with a confirmed booking" do
      new_hirer = create(:user)
      overlapping = build(:booking,
        rv_listing: listing,
        user: new_hirer,
        status: "confirmed",
        start_date: 10.days.from_now,
        end_date: 3.weeks.from_now
      )
      expect(overlapping).not_to be_valid
      expect(overlapping.errors[:base]).to include("overlaps with an existing confirmed booking")
    end

    it "is valid when not overlapping with confirmed bookings" do
      new_hirer = create(:user)
      non_overlapping = build(:booking,
        rv_listing: listing,
        user: new_hirer,
        start_date: 3.weeks.from_now,
        end_date: 4.weeks.from_now
      )
      expect(non_overlapping).to be_valid
    end

    it "allows overlapping with pending bookings" do
      new_hirer = create(:user)
      pending_overlap = build(:booking,
        rv_listing: listing,
        user: new_hirer,
        start_date: 10.days.from_now,
        end_date: 3.weeks.from_now
      )
      expect(pending_overlap).to be_valid
    end
  end
end
