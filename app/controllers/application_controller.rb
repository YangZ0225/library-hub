class ApplicationController < ActionController::Base
  helper_method :current_user, :logged_in?, :admin?

  private

  def logged_in?
    user_signed_in?
  end

  def admin?
    logged_in? && current_user.admin?
  end

  def require_login
    unless logged_in?
      flash[:alert] = "Please log in first."
      redirect_to new_user_session_path
    end
  end

  def require_admin
    unless admin?
      flash[:alert] = "Access denied."
      redirect_to root_path
    end
  end
end