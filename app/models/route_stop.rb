# A stop on "What you'll see on the route": the numbered timeline on the tour page.
class RouteStop < ApplicationRecord
  belongs_to :tour

  validates :title, presence: true
  validates :position, numericality: { only_integer: true }
end
