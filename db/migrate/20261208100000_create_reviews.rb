# Traveller reviews under "What travellers say" on the tour page, with the rating summary under the title.
class CreateReviews < ActiveRecord::Migration[8.1]
  def change
    create_table :reviews do |t|
      t.references :tour, null: false, foreign_key: true
      t.string :author_name, null: false
      t.string :author_origin
      t.integer :rating, null: false
      t.text :body, null: false
      t.date :reviewed_on
      t.string :source
      t.integer :position, null: false, default: 0
      t.timestamps
      t.check_constraint "rating BETWEEN 1 AND 5", name: "reviews_rating_range"
    end
  end
end
