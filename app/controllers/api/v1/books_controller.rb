class Api::V1::BooksController < Api::V1::BaseController
  skip_before_action :authenticate_api_user!, only: [:index, :show]
  before_action :set_book, only: [:show, :update, :destroy]

  # GET /api/v1/books
  def index
    books = Book.includes(:categories, :reviews).all
    books = books.where("title LIKE ? OR author LIKE ?",
                        "%#{params[:search]}%", "%#{params[:search]}%") if params[:search].present?
    render json: books.map { |b| book_json(b) }
  end

  # GET /api/v1/books/:id
  def show
    render json: book_detail_json(@book)
  end

  # POST /api/v1/books
  def create
    return render json: { error: "Admin only" }, status: :forbidden unless api_admin?
    book = Book.new(book_params)
    if book.save
      render json: book_json(book), status: :created
    else
      render json: { errors: book.errors.full_messages }, status: :unprocessable_entity
    end
  end

  # PATCH /api/v1/books/:id
  def update
    return render json: { error: "Admin only" }, status: :forbidden unless api_admin?
    if @book.update(book_params)
      render json: book_json(@book)
    else
      render json: { errors: @book.errors.full_messages }, status: :unprocessable_entity
    end
  end

  # DELETE /api/v1/books/:id
  def destroy
    return render json: { error: "Admin only" }, status: :forbidden unless api_admin?
    @book.destroy
    render json: { message: "Book deleted" }
  end

  private

  def set_book
    @book = Book.find(params[:id])
  rescue ActiveRecord::RecordNotFound
    render json: { error: "Book not found" }, status: :not_found
  end

  def book_params
    params.permit(:title, :author, :isbn, :description, :total_copies, :available_copies)
  end

  def book_json(book)
    {
      id:               book.id,
      title:            book.title,
      author:           book.author,
      isbn:             book.isbn,
      available_copies: book.available_copies,
      total_copies:     book.total_copies,
      average_rating:   book.average_rating,
      categories:       book.categories.map { |c| { id: c.id, name: c.name } }
    }
  end

  def book_detail_json(book)
    book_json(book).merge(
      description: book.description,
      reviews: book.reviews.includes(:user).map { |r|
        {
          id:         r.id,
          rating:     r.rating,
          content:    r.content,
          user_name:  r.user.name,
          created_at: r.created_at
        }
      }
    )
  end
end