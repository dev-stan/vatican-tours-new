# A travel tips guide at /travel-tips/<slug>: a pillar page, linked from the header.
class TravelTip < ApplicationRecord
  include Publishable
  include PromotesTours
  include Regional

  # Tour pages that list this post under "Further reading".
  has_many :planning_articles, as: :article, dependent: :destroy

  # Blog posts written in support of this guide. It lists them once they're live.
  has_many :blog_posts, dependent: :nullify
end
