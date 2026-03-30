class Api::V1::BaseController < ActionController::API
  before_action :authenticate_api_user!

  private

  def authenticate_api_user!
    header = request.headers["Authorization"]
    token = header.split(" ").last if header
    begin
      decoded = JsonWebToken.decode(token)
      @current_api_user = User.find(decoded[:user_id])
    rescue ActiveRecord::RecordNotFound, JWT::DecodeError, NoMethodError
      render json: { error: "Unauthorized" }, status: :unauthorized
    end
  end

  def current_api_user
    @current_api_user
  end

  def api_admin?
    current_api_user&.admin?
  end
end