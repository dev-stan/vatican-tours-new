# A booking button under a blog post or travel tip, or a tour card at the bottom of a newsletter article.
class PromotedTour < ApplicationRecord
  belongs_to :post, polymorphic: true
  belongs_to :tour

  validates :position, numericality: { only_integer: true }
  validates :hours, numericality: { greater_than: 0, less_than: 100 }, allow_nil: true

  def button_label = label.presence || "Book #{tour.title}"

  # With hours, the post shows it as a tour card with a time bar instead of a button.
  def card? = hours.present?
end
