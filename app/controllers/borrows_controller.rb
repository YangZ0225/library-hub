class BorrowsController < ApplicationController
  before_action :require_login

  def index
    if admin?
      @borrows = Borrow.includes(:user, :book).order(borrowed_at: :desc)
    else
      @borrows = current_user.borrows.includes(:book).order(borrowed_at: :desc)
    end
  end

  def create
    @book = Book.find(params[:book_id])
    if !@book.available?
      flash[:alert] = "Sorry, no copies available."
      redirect_to @book and return
    end
    if current_user.borrows.exists?(book: @book, status: "active")
      flash[:alert] = "You already borrowed this book."
      redirect_to @book and return
    end
    @borrow = current_user.borrows.build(
      book: @book,
      borrowed_at: Date.today,
      due_date: Date.today + 14,
      status: "active"
    )
    if @borrow.save
      @book.decrement!(:available_copies)
      flash[:notice] = "Book borrowed! Due date: #{@borrow.due_date}."
      redirect_to borrows_path
    else
      flash[:alert] = "Could not borrow book."
      redirect_to @book
    end
  end

  def update
    @borrow = Borrow.find(params[:id])
    authorize_borrow
    if @borrow.update(status: "returned", returned_at: Date.today)
      @borrow.book.increment!(:available_copies)
      flash[:notice] = "Book returned successfully."
    else
      flash[:alert] = "Could not return book."
    end
    redirect_to borrows_path
  end

  def destroy
    @borrow = Borrow.find(params[:id])
    authorize_borrow
    @borrow.book.increment!(:available_copies) if @borrow.status == "active"
    @borrow.destroy
    flash[:notice] = "Borrow record deleted."
    redirect_to borrows_path
  end

  private

  def authorize_borrow
    unless admin? || @borrow.user == current_user
      flash[:alert] = "Access denied."
      redirect_to root_path
    end
  end
end