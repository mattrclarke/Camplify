class AuthenticationController < ApplicationController
  skip_before_action :authorize_request

  def signup
    user = User.new(signup_params)

    if user.save
      token = JsonWebToken.encode(user_id: user.id)
      render json: { token: token, user: user_response(user) }, status: :created
    else
      render json: { errors: user.errors.full_messages }, status: :unprocessable_entity
    end
  end

  def login
    user = User.find_by(email: params[:email]&.downcase)

    if user&.authenticate(params[:password])
      token = JsonWebToken.encode(user_id: user.id)
      render json: { token: token, user: user_response(user) }, status: :ok
    else
      render json: { errors: [ "Invalid email or password" ] }, status: :unauthorized
    end
  end

  private

  def signup_params
    params.permit(:name, :email, :password, :password_confirmation)
  end

  def user_response(user)
    { id: user.id, name: user.name, email: user.email }
  end
end
