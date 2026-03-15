class BookingsController < ApplicationController
  before_action :set_booking, only: [ :confirm, :reject ]
  before_action :authorize_listing_owner!, only: [ :confirm, :reject ]

  def index
    owned_listing_ids = @current_user.rv_listings.pluck(:id)

    bookings = Booking.where(user_id: @current_user.id)
                      .or(Booking.where(rv_listing_id: owned_listing_ids))
                      .includes(:rv_listing)

    render json: bookings.map { |b| booking_response(b) }
  end

  def create
    listing = RvListing.find(params[:listing_id])

    if listing.user_id == @current_user.id
      render json: { errors: [ "Cannot book your own listing" ] }, status: :forbidden
      return
    end

    booking = listing.bookings.build(booking_params.merge(user: @current_user))

    if booking.save
      render json: booking_response(booking), status: :created
    else
      render json: { errors: booking.errors.full_messages }, status: :unprocessable_entity
    end
  rescue ActiveRecord::RecordNotFound
    render json: { errors: [ "Listing not found" ] }, status: :not_found
  end

  def confirm
    @booking.update!(status: "confirmed")
    render json: booking_response(@booking)
  end

  def reject
    @booking.update!(status: "rejected")
    render json: booking_response(@booking)
  end

  private

  def set_booking
    @booking = Booking.find(params[:id])
  rescue ActiveRecord::RecordNotFound
    render json: { errors: [ "Booking not found" ] }, status: :not_found
  end

  def authorize_listing_owner!
    return if @booking.rv_listing.user_id == @current_user.id

    render json: { errors: [ "Forbidden" ] }, status: :forbidden
  end

  def booking_params
    params.permit(:start_date, :end_date)
  end

  def booking_response(booking)
    {
      id: booking.id,
      start_date: booking.start_date,
      end_date: booking.end_date,
      status: booking.status,
      user_id: booking.user_id,
      rv_listing_id: booking.rv_listing_id,
      listing: {
        id: booking.rv_listing.id,
        title: booking.rv_listing.title,
        location: booking.rv_listing.location,
        price_per_day: booking.rv_listing.price_per_day.to_s
      },
      created_at: booking.created_at,
      updated_at: booking.updated_at
    }
  end
end
