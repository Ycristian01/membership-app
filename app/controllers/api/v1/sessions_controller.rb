class Api::V1::SessionsController < Api::V1::BaseController
  skip_before_action :authenticate_user_from_token!, only: [ :create ]

  def create
    result = UserAuthenticationService.sign_in(sign_in_params)

    if result[:success]
      render json: UserSerializer.new(result[:user], {
        meta: {
          message: "Signed in successfully",
          token: result[:token]
        }
      }).serializable_hash, status: :ok
    else
      render json: {
        errors: [ {
          status: "401",
          title: "Authentication failed",
          detail: result[:message]
        } ]
      }, status: :unauthorized
    end
  end

  def destroy
    if current_user
      current_user.update!(jti: SecureRandom.uuid)

      render json: {
        data: {
          message: "Signed out successfully"
        }
      }, status: :ok
    else
      render json: {
        errors: [ {
          status: "401",
          title: "User has no active session",
          detail: "No active session found"
        } ]
      }, status: :unauthorized
    end
  end

  private

  def sign_in_params
    params.require(:user).permit(:email, :password)
  end
end
