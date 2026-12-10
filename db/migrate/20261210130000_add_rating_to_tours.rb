# The star rating shown under a tour's title and sent to search engines, set in the admin. Until it's set,
# the page falls back to the average of the tour's reviews.
class AddRatingToTours < ActiveRecord::Migration[8.1]
  def change
    add_column :tours, :rating, :decimal, precision: 2, scale: 1
    add_check_constraint :tours, "rating IS NULL OR rating BETWEEN 1 AND 5", name: "tours_rating_range"
  end
end
