class Api::V1::ReviewsController < Api::V1::BaseController
  skip_before_action :authenticate_api_user!, only: [:index]

  # GET /api/v1/reviews?book_id=1
  def index
    reviews = params[:book_id].present? ?
      Review.includes(:user, :book).where(book_id: params[:book_id]) :
      Review.includes(:user, :book).all
    render json: reviews.map { |r|
      {
        id:        r.id,
        rating:    r.rating,
        content:   r.content,
        user_name: r.user.name,
        book:      { id: r.book.id, title: r.book.title },
        created_at: r.created_at
      }
    }
  end

  # POST /api/v1/reviews
  def create
    book = Book.find(params[:book_id])
    review = book.reviews.build(
      rating:  params[:rating],
      content: params[:content],
      user:    current_api_user
    )
    if review.save
      render json: {
        id:      review.id,
        rating:  review.rating,
        content: review.content,
        message: "Review submitted"
      }, status: :created
    else
      render json: { errors: review.errors.full_messages }, status: :unprocessable_entity
    end
  rescue ActiveRecord::RecordNotFound
    render json: { error: "Book not found" }, status: :not_found
  end

  # DELETE /api/v1/reviews/:id
  def destroy
    review = Review.find(params[:id])
    unless api_admin? || review.user == current_api_user
      return render json: { error: "Forbidden" }, status: :forbidden
    end
    review.destroy
    render json: { message: "Review deleted" }
  rescue ActiveRecord::RecordNotFound
    render json: { error: "Review not found" }, status: :not_found
  end
end