class Api::V1::UsersController < Api::V1::BaseController

  # GET /api/v1/users/:id
  def show
    user = User.find(params[:id])
    unless api_admin? || user == current_api_user
      return render json: { error: "Forbidden" }, status: :forbidden
    end
    render json: {
      id:      user.id,
      name:    user.name,
      email:   user.email,
      role:    user.role,
      borrows: user.borrows.count,
      reviews: user.reviews.count
    }
  rescue ActiveRecord::RecordNotFound
    render json: { error: "User not found" }, status: :not_found
  end

  # PATCH /api/v1/users/:id
  def update
    user = User.find(params[:id])
    unless api_admin? || user == current_api_user
      return render json: { error: "Forbidden" }, status: :forbidden
    end
    if user.update(params.permit(:name, :email))
      render json: { id: user.id, name: user.name, email: user.email }
    else
      render json: { errors: user.errors.full_messages }, status: :unprocessable_entity
    end
  rescue ActiveRecord::RecordNotFound
    render json: { error: "User not found" }, status: :not_found
  end
end