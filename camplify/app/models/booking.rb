class Booking < ApplicationRecord
  STATUSES = %w[pending confirmed rejected].freeze

  belongs_to :user
  belongs_to :rv_listing

  validates :start_date, presence: true
  validates :end_date, presence: true
  validates :status, inclusion: { in: STATUSES }

  validate :end_date_after_start_date
  validate :hirer_is_not_owner
  validate :no_overlapping_confirmed_bookings

  private

  def end_date_after_start_date
    return if start_date.blank? || end_date.blank?

    if end_date <= start_date
      errors.add(:end_date, "must be after start date")
    end
  end

  def hirer_is_not_owner
    return if user.blank? || rv_listing.blank?

    if user_id == rv_listing.user_id
      errors.add(:user, "cannot book their own listing")
    end
  end

  def no_overlapping_confirmed_bookings
    return if rv_listing.blank? || start_date.blank? || end_date.blank?
    return unless status == "confirmed"

    overlapping = rv_listing.bookings
      .where(status: "confirmed")
      .where.not(id: id)
      .where("start_date < ? AND end_date > ?", end_date, start_date)

    if overlapping.exists?
      errors.add(:base, "overlaps with an existing confirmed booking")
    end
  end
end
