class ListingsController < ApplicationController
  skip_before_action :authorize_request, only: [ :index, :show ]
  before_action :set_listing, only: [ :show, :update, :destroy ]
  before_action :authorize_owner!, only: [ :update, :destroy ]

  def index
    listings = RvListing.all
    render json: listings, each_serializer: nil
  end

  def show
    render json: listing_response(@listing)
  end

  def create
    listing = @current_user.rv_listings.build(listing_params)

    if listing.save
      render json: listing_response(listing), status: :created
    else
      render json: { errors: listing.errors.full_messages }, status: :unprocessable_entity
    end
  end

  def update
    if @listing.update(listing_params)
      render json: listing_response(@listing)
    else
      render json: { errors: @listing.errors.full_messages }, status: :unprocessable_entity
    end
  end

  def destroy
    @listing.destroy
    head :no_content
  end

  private

  def set_listing
    @listing = RvListing.find(params[:id])
  rescue ActiveRecord::RecordNotFound
    render json: { errors: [ "Listing not found" ] }, status: :not_found
  end

  def authorize_owner!
    return if @listing.user_id == @current_user.id

    render json: { errors: [ "Forbidden" ] }, status: :forbidden
  end

  def listing_params
    params.permit(:title, :description, :location, :price_per_day)
  end

  def listing_response(listing)
    {
      id: listing.id,
      title: listing.title,
      description: listing.description,
      location: listing.location,
      price_per_day: listing.price_per_day.to_s,
      user_id: listing.user_id,
      created_at: listing.created_at,
      updated_at: listing.updated_at
    }
  end
end
