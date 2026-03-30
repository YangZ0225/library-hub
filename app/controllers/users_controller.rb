class UsersController < ApplicationController
  before_action :require_login, only: [:show, :edit, :update]
  before_action :correct_user,  only: [:edit, :update]

  def new
    redirect_to root_path if logged_in?
    @user = User.new
  end

  def create
    @user = User.new(user_params)
    @user.email = @user.email.downcase.strip
    if @user.save
      session[:user_id] = @user.id
      flash[:notice] = "Account created! Welcome, #{@user.name}!"
      redirect_to root_path
    else
      render :new, status: :unprocessable_entity
    end
  end

  def show
    @user = User.find(params[:id])
    @borrows = @user.borrows.includes(:book).order(borrowed_at: :desc)
    @reviews = @user.reviews.includes(:book).order(created_at: :desc)
  end

  def edit
    @user = User.find(params[:id])
  end

  def update
    @user = User.find(params[:id])
    if @user.update(user_params)
      flash[:notice] = "Profile updated."
      redirect_to @user
    else
      render :edit, status: :unprocessable_entity
    end
  end

  private

  def user_params
    params.require(:user).permit(:name, :email, :password, :password_confirmation)
  end

  def correct_user
    @user = User.find(params[:id])
    unless current_user == @user || admin?
      flash[:alert] = "Access denied."
      redirect_to root_path
    end
  end
end