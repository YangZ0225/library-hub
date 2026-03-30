class Api::V1::CategoriesController < Api::V1::BaseController
  skip_before_action :authenticate_api_user!, only: [:index, :show]

  # GET /api/v1/categories
  def index
    categories = Category.includes(:books).all
    render json: categories.map { |c|
      {
        id:          c.id,
        name:        c.name,
        description: c.description,
        book_count:  c.books.count
      }
    }
  end

  # GET /api/v1/categories/:id
  def show
    category = Category.find(params[:id])
    render json: {
      id:          category.id,
      name:        category.name,
      description: category.description,
      books:       category.books.map { |b|
        { id: b.id, title: b.title, author: b.author, available_copies: b.available_copies }
      }
    }
  rescue ActiveRecord::RecordNotFound
    render json: { error: "Category not found" }, status: :not_found
  end

  # POST /api/v1/categories
  def create
    return render json: { error: "Admin only" }, status: :forbidden unless api_admin?
    category = Category.new(params.permit(:name, :description))
    if category.save
      render json: { id: category.id, name: category.name }, status: :created
    else
      render json: { errors: category.errors.full_messages }, status: :unprocessable_entity
    end
  end

  # DELETE /api/v1/categories/:id
  def destroy
    return render json: { error: "Admin only" }, status: :forbidden unless api_admin?
    Category.find(params[:id]).destroy
    render json: { message: "Category deleted" }
  rescue ActiveRecord::RecordNotFound
    render json: { error: "Category not found" }, status: :not_found
  end
end