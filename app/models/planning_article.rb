# A card under "Further reading" on the tour page: a travel tip, blog post or newsletter article picked for the tour in the admin.
class PlanningArticle < ApplicationRecord
  ARTICLE_TYPES = %w[TravelTip BlogPost NewsletterArticle].freeze

  belongs_to :tour
  belongs_to :article, polymorphic: true

  validates :article_type, inclusion: { in: ARTICLE_TYPES }
  validates :position, numericality: { only_integer: true }
end
