class MessagesController < ApplicationController
  before_action :set_listing

  def index
    messages = @listing.messages.includes(:user).order(created_at: :asc)
    render json: messages.map { |m| message_response(m) }
  end

  def create
    message = @listing.messages.build(message_params.merge(user: @current_user))

    if message.save
      render json: message_response(message), status: :created
    else
      render json: { errors: message.errors.full_messages }, status: :unprocessable_entity
    end
  end

  private

  def set_listing
    @listing = RvListing.find(params[:listing_id])
  rescue ActiveRecord::RecordNotFound
    render json: { errors: [ "Listing not found" ] }, status: :not_found
  end

  def message_params
    params.permit(:content)
  end

  def message_response(message)
    {
      id: message.id,
      content: message.content,
      user_id: message.user_id,
      rv_listing_id: message.rv_listing_id,
      sender_name: message.user.name,
      created_at: message.created_at
    }
  end
end
