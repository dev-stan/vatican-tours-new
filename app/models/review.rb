# A traveller review under "What travellers say" on the tour page. The first one, by position, is also
# quoted beside the booking button. Every review counts toward the star rating under the title.
class Review < ApplicationRecord
  belongs_to :tour

  validates :author_name, :body, presence: true
  validates :rating, numericality: { only_integer: true, in: 1..5 }
  validates :position, numericality: { only_integer: true }

  # "Luke & Ann · Chicago, USA · October 2026"
  def byline
    [ author_name, author_origin.presence, reviewed_on&.strftime("%B %Y") ].compact.join(" · ")
  end
end
