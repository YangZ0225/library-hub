class Book < ApplicationRecord
  has_many :borrows, dependent: :destroy
  has_many :borrowers, through: :borrows, source: :user
  has_many :reviews, dependent: :destroy
  has_many :book_categories, dependent: :destroy
  has_many :categories, through: :book_categories

  validates :title, presence: true
  validates :author, presence: true
  validates :total_copies, numericality: { greater_than_or_equal_to: 0 }
  validates :available_copies, numericality: { greater_than_or_equal_to: 0 }

  def available?
    available_copies > 0
  end

  def average_rating
    return 0 if reviews.empty?
    reviews.average(:rating).round(1)
  end
end