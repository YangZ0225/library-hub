class Api::V1::AuthController < ActionController::API
  # POST /api/v1/auth/login
  def login
    user = User.find_by(email: params[:email]&.downcase&.strip)
    if user&.valid_password?(params[:password])
      token = JsonWebToken.encode(user_id: user.id)
      render json: {
        message: "Login successful",
        token: token,
        user: {
          id:    user.id,
          name:  user.name,
          email: user.email,
          role:  user.role
        }
      }, status: :ok
    else
      render json: { error: "Invalid email or password" }, status: :unauthorized
    end
  end

  # POST /api/v1/auth/register
  def register
    user = User.new(
      name:                  params[:name],
      email:                 params[:email]&.downcase&.strip,
      password:              params[:password],
      password_confirmation: params[:password_confirmation],
      role:                  "user"
    )
    if user.save
      token = JsonWebToken.encode(user_id: user.id)
      render json: {
        message: "Registration successful",
        token: token,
        user: {
          id:    user.id,
          name:  user.name,
          email: user.email,
          role:  user.role
        }
      }, status: :created
    else
      render json: { errors: user.errors.full_messages }, status: :unprocessable_entity
    end
  end

  # DELETE /api/v1/auth/logout
  def logout
    render json: { message: "Logged out successfully" }, status: :ok
  end
end