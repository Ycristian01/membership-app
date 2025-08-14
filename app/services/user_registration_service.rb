class UserRegistrationService
  class << self
    def register(params)
      user = User.new(params)
      user.jti = SecureRandom.uuid

      if user.save
        token = generate_jwt_token(user)

        {
          success: true,
          user: user,
          token: token,
          message: "User registered successfully"
        }
      else
        {
          success: false,
          errors: user.errors.full_messages
        }
      end
    rescue StandardError => e
      Rails.logger.error "Registration error: #{e.message}"
      {
        success: false,
        errors: [ "Registration failed. Please try again." ]
      }
    end

    def update_profile(user, params)
      params = params.reject { |_, v| v.blank? } if params[:password].blank?

      if user.update(params)
        {
          success: true,
          user: user.reload,
          message: "Profile updated successfully"
        }
      else
        {
          success: false,
          errors: user.errors.full_messages
        }
      end
    rescue StandardError => e
      Rails.logger.error "Profile update error: #{e.message}"
      {
        success: false,
        errors: [ "Profile update failed. Please try again." ]
      }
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
  end
end
