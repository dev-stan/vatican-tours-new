# A question under "Frequently asked questions" on the tour page. One without an answer yet stays off the page.
class TourFaq < ApplicationRecord
  belongs_to :tour

  scope :answered, -> { where.not(answer: [ nil, "" ]) }

  validates :question, presence: true
  validates :position, numericality: { only_integer: true }
end
