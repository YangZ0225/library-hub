class Borrow < ApplicationRecord
  belongs_to :user
  belongs_to :book

  validates :borrowed_at, presence: true
  validates :due_date, presence: true
  validates :status, inclusion: { in: %w[active returned overdue] }

  scope :active, -> { where(status: "active") }
  scope :overdue, -> { where(status: "overdue") }

  def overdue?
    status == "active" && due_date < Date.today
  end
end