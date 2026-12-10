# The number in "from N reviews" on a tour page, set in the admin. Existing tours get a random count from 50 to 110.
# Until it's set, the page falls back to the number of reviews on the tour.
class AddReviewCountToTours < ActiveRecord::Migration[8.1]
  class Tour < ActiveRecord::Base
    self.table_name = "tours"
  end

  def up
    add_column :tours, :review_count, :integer
    add_check_constraint :tours, "review_count IS NULL OR review_count >= 0", name: "tours_review_count_non_negative"

    Tour.reset_column_information
    Tour.find_each { |tour| tour.update_columns(review_count: rand(50..110)) }
  end

  def down
    remove_check_constraint :tours, name: "tours_review_count_non_negative"
    remove_column :tours, :review_count
  end
end
