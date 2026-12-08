# Gives every tour five placeholder reviews so "What travellers say" has something to show.
# Lorem ipsum: replace them with real reviews in the admin before relying on the page's star rating.
# A tour that already has reviews is left alone, so this is safe to re-run.
class AddPlaceholderReviewsToTours < ActiveRecord::Migration[8.1]
  class Tour < ActiveRecord::Base
    self.table_name = "tours"
  end

  class Review < ActiveRecord::Base
    self.table_name = "reviews"
  end

  REVIEWS = [
    [ "Luke & Ann", "Chicago, USA", 5, "Lorem ipsum dolor sit amet, consectetur adipiscing elit. Sed do eiusmod tempor incididunt ut labore et dolore magna aliqua, ut enim ad minim veniam." ],
    [ "Maria", "Madrid, Spain", 5, "Quis nostrud exercitation ullamco laboris nisi ut aliquip ex ea commodo consequat. Duis aute irure dolor in reprehenderit in voluptate velit esse." ],
    [ "Tom", "London, UK", 5, "Excepteur sint occaecat cupidatat non proident, sunt in culpa qui officia deserunt mollit anim id est laborum. Lorem ipsum dolor sit amet." ],
    [ "Sophie", "Lyon, France", 4, "Curabitur pretium tincidunt lacus. Nulla gravida orci a odio, et tempus feugiat nisl, nullam varius turpis et commodo pharetra." ],
    [ "Daniel", "Toronto, Canada", 5, "Integer in mauris eu nibh euismod gravida. Duis ac tellus et risus vulputate vehicula, donec lobortis risus a elit etiam tempor." ]
  ].freeze

  def up
    Tour.find_each do |tour|
      next if Review.exists?(tour_id: tour.id)

      REVIEWS.each_with_index do |(author_name, author_origin, rating, body), position|
        Review.create!(tour_id: tour.id, author_name:, author_origin:, rating:, body:, position:,
                       reviewed_on: Date.new(2026, 10 - position, 1), source: "Own bookings")
      end
    end
  end

  def down
    Review.where(body: REVIEWS.map(&:last)).delete_all
  end
end
