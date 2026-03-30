class ReviewsController < ApplicationController
  before_action :require_login

  def new
    @book = Book.find(params[:book_id])
    @review = Review.new
  end

  def create
    @book = Book.find(params[:book_id])
    @review = @book.reviews.build(review_params)
    @review.user = current_user
    if @review.save
      flash[:notice] = "Review submitted!"
      redirect_to @book
    else
      flash.now[:alert] = @review.errors.full_messages.join(", ")
      render "books/show", status: :unprocessable_entity
    end
  end

  def destroy
    @book = Book.find(params[:book_id])
    @review = @book.reviews.find(params[:id])
    if admin? || @review.user == current_user
      @review.destroy
      flash[:notice] = "Review deleted."
    else
      flash[:alert] = "Access denied."
    end
    redirect_to @book
  end

  private

  def review_params
    params.require(:review).permit(:rating, :content)
  end
end