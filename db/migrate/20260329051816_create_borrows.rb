class CreateBorrows < ActiveRecord::Migration[7.1]
  def change
    create_table :borrows do |t|
      t.references :user, null: false, foreign_key: true
      t.references :book, null: false, foreign_key: true
      t.date :borrowed_at
      t.date :due_date
      t.date :returned_at
      t.string :status

      t.timestamps
    end
  end
end
