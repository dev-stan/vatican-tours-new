# A card under "Plan your visit" on the tour page: a travel tip or blog post picked for the tour in the admin.
class PlanningArticle < ApplicationRecord
  ARTICLE_TYPES = %w[TravelTip BlogPost].freeze

  belongs_to :tour
  belongs_to :article, polymorphic: true

  validates :article_type, inclusion: { in: ARTICLE_TYPES }
  validates :position, numericality: { only_integer: true }

  def kicker = article.is_a?(TravelTip) ? "Guide" : "Article"
end
