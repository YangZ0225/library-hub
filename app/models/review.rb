class Review < ApplicationRecord
  belongs_to :user
  belongs_to :book

  validates :rating, presence: true,
            numericality: { only_integer: true, greater_than_or_equal_to: 1, less_than_or_equal_to: 5 }
  validates :content, presence: true, length: { minimum: 10 }
  validates :user_id, uniqueness: { scope: :book_id, message: "can only review a book once" }
end