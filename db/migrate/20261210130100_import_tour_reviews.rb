require_relative "20261208100300_add_placeholder_reviews_to_tours" unless defined?(AddPlaceholderReviewsToTours)

# Replaces the lorem ipsum placeholder reviews with three written reviews per tour, and sets each tour's star
# rating, from db/seeds/reviews/*.yml. A tour is found by slug, or by code where its slug has since changed.
# Reviews entered in the admin are kept: a tour that still has any gets no new ones, and a rating set in the
# admin isn't overwritten. db/seeds.rb runs the same import, so this is safe to re-run.
class ImportTourReviews < ActiveRecord::Migration[8.1]
  FILES = Rails.root.glob("db/seeds/reviews/*.yml").sort
  PLACEHOLDER_BODIES = AddPlaceholderReviewsToTours::REVIEWS.map(&:last)

  class Tour < ActiveRecord::Base
    self.table_name = "tours"
  end

  class Review < ActiveRecord::Base
    self.table_name = "reviews"
  end

  def self.entries
    FILES.flat_map { |file| YAML.load_file(file, permitted_classes: [ Date ]) }
  end

  def up
    Review.where(body: PLACEHOLDER_BODIES).delete_all

    self.class.entries.each do |entry|
      tour = Tour.find_by(slug: entry["slug"]) || Tour.find_by(code: entry["code"])
      next say("#{entry["slug"]}: not found, skipped") unless tour

      tour.update_columns(rating: entry["rating"]) if tour.rating.nil?
      next if Review.exists?(tour_id: tour.id)

      entry["reviews"].each_with_index do |review, position|
        Review.create!(tour_id: tour.id, author_name: review["name"], author_origin: review["from"],
                       rating: review["stars"], body: review["text"], reviewed_on: review["date"], position:)
      end
    end
  end

  def down
    Review.where(body: self.class.entries.flat_map { |entry| entry["reviews"].map { |review| review["text"] } }).delete_all
    Tour.update_all(rating: nil)
  end
end
