require "test_helper"

class ReviewTest < ActiveSupport::TestCase
  test "needs a name, a review and a rating from 1 to 5" do
    review = tours(:ancient_rome).reviews.new(rating: 6)
    assert_not review.valid?
    assert_includes review.errors[:author_name], "can't be blank"
    assert_includes review.errors[:body], "can't be blank"
    assert_includes review.errors[:rating], "must be in 1..5"
  end

  test "byline shows name and origin, never the date, and leaves out what isn't known" do
    review = Review.new(author_name: "Tom", author_origin: "London, UK", reviewed_on: Date.new(2026, 9, 14))
    assert_equal "Tom · London, UK", review.byline
    assert_equal "Tom", Review.new(author_name: "Tom").byline
  end

  test "without a star rating of its own, the tour averages its reviews to one decimal" do
    tour = tours(:ancient_rome)
    assert_nil tour.display_rating
    [ 5, 5, 4 ].each { |rating| tour.reviews.create!(author_name: "Guest", rating:, body: "Good.") }
    assert_equal 4.7, tour.reload.display_rating
  end

  test "a star rating set on the tour wins over its reviews" do
    tour = tours(:ancient_rome)
    tour.reviews.create!(author_name: "Guest", rating: 5, body: "Good.")
    tour.update!(rating: 4.6)
    assert_equal 4.6, tour.reload.display_rating
    assert_not tour.update(rating: 5.5)
  end
end
