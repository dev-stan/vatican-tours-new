# A booking button, or a tour card, under a blog post or travel tip.
class PromotedTour < ApplicationRecord
  belongs_to :post, polymorphic: true
  belongs_to :tour

  validates :position, numericality: { only_integer: true }
  validates :hours, numericality: { greater_than: 0, less_than: 100 }, allow_nil: true

  def button_label = label.presence || "Book #{tour.title}"

  # With hours, the post shows it as a tour card with a time bar instead of a button.
  def card? = hours.present?
end
