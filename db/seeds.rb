# Clean data
Review.destroy_all
Borrow.destroy_all
BookCategory.destroy_all
Book.destroy_all
Category.destroy_all
User.destroy_all

# Build user
admin = User.create!(
  name: "Admin User",
  email: "admin@libraryhub.com",
  password: "password123",
  password_confirmation: "password123",
  role: "admin"
)

user1 = User.create!(
  name: "Alice Smith",
  email: "alice@example.com",
  password: "password123",
  password_confirmation: "password123",
  role: "user"
)

user2 = User.create!(
  name: "Bob Jones",
  email: "bob@example.com",
  password: "password123",
  password_confirmation: "password123",
  role: "user"
)

# Create categories
fiction     = Category.create!(name: "Fiction",      description: "Novels and stories")
science     = Category.create!(name: "Science",      description: "Scientific books")
technology  = Category.create!(name: "Technology",   description: "Tech and programming")
history     = Category.create!(name: "History",      description: "Historical books")

# Create books
book1 = Book.create!(
  title: "The Great Gatsby",
  author: "F. Scott Fitzgerald",
  isbn: "978-0743273565",
  description: "A story of the Jazz Age.",
  total_copies: 5,
  available_copies: 4
)

book2 = Book.create!(
  title: "Clean Code",
  author: "Robert C. Martin",
  isbn: "978-0132350884",
  description: "A handbook of agile software craftsmanship.",
  total_copies: 3,
  available_copies: 2
)

book3 = Book.create!(
  title: "A Brief History of Time",
  author: "Stephen Hawking",
  isbn: "978-0553380163",
  description: "From the Big Bang to Black Holes.",
  total_copies: 4,
  available_copies: 4
)

book4 = Book.create!(
  title: "Sapiens",
  author: "Yuval Noah Harari",
  isbn: "978-0062316097",
  description: "A Brief History of Humankind.",
  total_copies: 6,
  available_copies: 5
)

# Binding categories
BookCategory.create!(book: book1, category: fiction)
BookCategory.create!(book: book2, category: technology)
BookCategory.create!(book: book3, category: science)
BookCategory.create!(book: book4, category: history)
BookCategory.create!(book: book4, category: science)

# Create borrowing record
borrow1 = Borrow.create!(
  user: user1,
  book: book1,
  borrowed_at: Date.today - 7,
  due_date: Date.today + 7,
  status: "active"
)

borrow2 = Borrow.create!(
  user: user2,
  book: book2,
  borrowed_at: Date.today - 20,
  due_date: Date.today - 6,
  returned_at: Date.today - 5,
  status: "returned"
)

# Create comment
Review.create!(
  user: user1,
  book: book3,
  rating: 5,
  content: "Absolutely fascinating! Hawking explains complex concepts beautifully."
)

Review.create!(
  user: user2,
  book: book1,
  rating: 4,
  content: "A classic American novel. The writing style is elegant and compelling."
)

puts "Seed data created!"
puts "Admin: admin@libraryhub.com / password123"
puts "User1: alice@example.com / password123"
puts "User2: bob@example.com / password123"