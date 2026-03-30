class Api::V1::BorrowsController < Api::V1::BaseController

  # GET /api/v1/borrows
  def index
    borrows = api_admin? ?
      Borrow.includes(:user, :book).all :
      current_api_user.borrows.includes(:book)
    render json: borrows.map { |b|
      {
        id:          b.id,
        book:        { id: b.book.id, title: b.book.title },
        user:        { id: b.user.id, name: b.user.name },
        borrowed_at: b.borrowed_at,
        due_date:    b.due_date,
        returned_at: b.returned_at,
        status:      b.status
      }
    }
  end

  # POST /api/v1/borrows
  def create
    book = Book.find(params[:book_id])
    if !book.available?
      return render json: { error: "No copies available" }, status: :unprocessable_entity
    end
    if current_api_user.borrows.exists?(book: book, status: "active")
      return render json: { error: "Already borrowed this book" }, status: :unprocessable_entity
    end
    borrow = current_api_user.borrows.create!(
      book:        book,
      borrowed_at: Date.today,
      due_date:    Date.today + 14,
      status:      "active"
    )
    book.decrement!(:available_copies)
    render json: {
      id:          borrow.id,
      book:        { id: book.id, title: book.title },
      borrowed_at: borrow.borrowed_at,
      due_date:    borrow.due_date,
      status:      borrow.status
    }, status: :created
  rescue ActiveRecord::RecordNotFound
    render json: { error: "Book not found" }, status: :not_found
  end

  # PATCH /api/v1/borrows/:id
  def update
    borrow = Borrow.find(params[:id])
    unless api_admin? || borrow.user == current_api_user
      return render json: { error: "Forbidden" }, status: :forbidden
    end
    borrow.update!(status: "returned", returned_at: Date.today)
    borrow.book.increment!(:available_copies)
    render json: { message: "Book returned", status: borrow.status }
  rescue ActiveRecord::RecordNotFound
    render json: { error: "Borrow not found" }, status: :not_found
  end

  # DELETE /api/v1/borrows/:id
  def destroy
    return render json: { error: "Admin only" }, status: :forbidden unless api_admin?
    borrow = Borrow.find(params[:id])
    borrow.book.increment!(:available_copies) if borrow.status == "active"
    borrow.destroy
    render json: { message: "Borrow deleted" }
  rescue ActiveRecord::RecordNotFound
    render json: { error: "Borrow not found" }, status: :not_found
  end
end