class UserAuthenticationService
  class << self
    def sign_in(params)
      user = User.find_by(email: params[:email])

      return error_response("Invalid email or password") unless user&.valid_password?(params[:password])

      token = generate_jwt_token(user)

      {
        success: true,
        user: user,
        token: token,
        message: "Signed in successfully"
      }
    rescue StandardError => e
      Rails.logger.error "Authentication error: #{e.message}"
      error_response("Authentication failed")
    end

    private

    def generate_jwt_token(user)
      payload = {
        sub: user.id,
        jti: user.jti,
        iat: Time.current.to_i,
        exp: 24.hours.from_now.to_i
      }

      JWT.encode(payload, ENV["DEVISE_SECRET_KEY"])
    end

    def error_response(message)
      {
        success: false,
        message: message
      }
    end
  end
end
