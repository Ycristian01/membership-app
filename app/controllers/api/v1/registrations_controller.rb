class Api::V1::RegistrationsController < Api::V1::BaseController
  skip_before_action :authenticate_user_from_token!, only: [ :create ]

  def create
    result = UserRegistrationService.register(sign_up_params)

    if result[:success]
      render json: UserSerializer.new(result[:user], {
        meta: {
          message: "User registered successfully",
          token: result[:token]
        }
      }).serializable_hash, status: :created
    else
      render json: {
        errors: result[:errors].map do |error|
          {
            status: "422",
            title: "Registration failed",
            detail: error
          }
        end
      }, status: :unprocessable_entity
    end
  end

  def update
    result = UserRegistrationService.update_profile(current_user, account_update_params)

    if result[:success]
      render json: UserSerializer.new(result[:user], {
        meta: { message: "Profile updated successfully" }
      }).serializable_hash, status: :ok
    else
      render json: {
        errors: result[:errors].map do |error|
          {
            status: "422",
            title: "Update failed",
            detail: error
          }
        end
      }, status: :unprocessable_entity
    end
  end

  private

  def sign_up_params
    params.require(:user).permit(:email, :password, :password_confirmation, :name)
  end

  def account_update_params
    params.require(:user).permit(:email, :name, :password, :password_confirmation, :current_password)
  end
end
