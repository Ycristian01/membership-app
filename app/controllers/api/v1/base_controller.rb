class Api::V1::BaseController < ApplicationController
  before_action :authenticate_user_from_token!

  rescue_from ActiveRecord::RecordNotFound, with: :record_not_found
  rescue_from ActiveRecord::RecordInvalid, with: :record_invalid
  rescue_from JWT::DecodeError, with: :invalid_token
  rescue_from JWT::ExpiredSignature, with: :expired_token

  private

  def authenticate_user_from_token!
    token = extract_token_from_header
    return render_unauthorized("Token missing") unless token

    begin
      decoded_token = JWT.decode(token, ENV["DEVISE_SECRET_KEY"])
      payload = decoded_token.first

      @current_user = User.find(payload["sub"])

      unless @current_user.jti == payload["jti"]
        render_unauthorized("Token has been revoked")
      end

    rescue JWT::ExpiredSignature
      render_unauthorized("Token has expired")
    rescue JWT::DecodeError
      render_unauthorized("Invalid token")
    rescue ActiveRecord::RecordNotFound
      render_unauthorized("User not found")
    end
  end

  def current_user
    @current_user
  end

  def authenticate_user!
    render_unauthorized("Authentication required") unless current_user
  end

  def extract_token_from_header
    auth_header = request.headers["Authorization"]
    auth_header&.split(" ")&.last if auth_header&.start_with?("Bearer ")
  end

  def render_unauthorized(message = "Unauthorized")
    render json: {
      errors: [ {
        status: "401",
        title: "Unauthorized",
        detail: message
      } ]
    }, status: :unauthorized
  end

  def record_not_found(exception)
    render json: {
      errors: [ {
        status: "404",
        title: "Record not found",
        detail: exception.message
      } ]
    }, status: :not_found
  end

  def record_invalid(exception)
    render json: {
      errors: exception.record.errors.full_messages.map do |message|
        {
          status: "422",
          title: "Validation failed",
          detail: message
        }
      end
    }, status: :unprocessable_entity
  end

  def invalid_token
    render_unauthorized("Invalid token format")
  end

  def expired_token
    render_unauthorized("Token has expired")
  end
end
