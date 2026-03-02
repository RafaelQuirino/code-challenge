class CreateReservations < ActiveRecord::Migration[8.1]
  def change
    create_table :reservations do |t|
      t.references :user, null: false, foreign_key: true
      t.references :book_copy, null: false, foreign_key: true

      t.timestamps
    end
  end
end
