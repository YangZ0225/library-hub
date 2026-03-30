class User < ApplicationRecord
  # Devise modules
  devise :database_authenticatable, :registerable,
         :recoverable, :rememberable, :validatable

  # Original
  has_many :borrows, dependent: :destroy
  has_many :books, through: :borrows
  has_many :reviews, dependent: :destroy

  validates :name, presence: true
  validates :role, inclusion: { in: %w[user admin] }

  before_validation :set_default_role

  def admin?
    role == "admin"
  end

  private

  def set_default_role
    self.role ||= "user"
  end
end