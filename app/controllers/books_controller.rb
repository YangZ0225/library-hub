class BooksController < ApplicationController
  before_action :require_login, except: [:index, :show]
  before_action :require_admin, only: [:new, :create, :edit, :update, :destroy]
  before_action :set_book, only: [:show, :edit, :update, :destroy]

  def index
    @books = Book.includes(:categories).all
    @books = @books.where("title LIKE ? OR author LIKE ?",
                          "%#{params[:search]}%", "%#{params[:search]}%") if params[:search].present?
    @books = @books.joins(:book_categories).where(book_categories: { category_id: params[:category_id] }) if params[:category_id].present?
    @categories = Category.all
  end

  def show
    @review = Review.new
    @reviews = @book.reviews.includes(:user).order(created_at: :desc)
    @borrow = Borrow.new
    @user_borrow = current_user&.borrows&.find_by(book: @book, status: "active")
  end

  def new
    @book = Book.new
    @categories = Category.all
  end

  def create
    @book = Book.new(book_params)
    if @book.save
      flash[:notice] = "Book added successfully."
      redirect_to @book
    else
      @categories = Category.all
      render :new, status: :unprocessable_entity
    end
  end

  def edit
    @categories = Category.all
  end

  def update
    if @book.update(book_params)
      flash[:notice] = "Book updated."
      redirect_to @book
    else
      @categories = Category.all
      render :edit, status: :unprocessable_entity
    end
  end

  def destroy
    @book.destroy
    flash[:notice] = "Book deleted."
    redirect_to books_path
  end

  private

  def set_book
    @book = Book.find(params[:id])
  end

  def book_params
    params.require(:book).permit(:title, :author, :isbn, :description,
                                 :total_copies, :available_copies, category_ids: [])
  end
end