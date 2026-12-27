# A blog post at /blog/<slug>: an SEO article, linked from the footer, that points readers to a travel tips guide.
class BlogPost < ApplicationRecord
  include Publishable
  include PromotesTours
  include Regional

  # Tour pages that list this post under "Further reading".
  has_many :planning_articles, as: :article, dependent: :destroy
  # Its places in newsletter issues.
  has_many :newsletter_issue_stories, dependent: :destroy

  belongs_to :travel_tip, optional: true

  # "Papal audience, Planning ahead" → ["Papal audience", "Planning ahead"]: shown after the region above the title.
  def topic_list = topics.to_s.split(",").map(&:strip).compact_blank

  # [question, answer] pairs, and the call-to-action box's [label, url] buttons, both in order, blanks dropped.
  def faq_entries = faqs.to_h.reject { |q, a| q.blank? || a.blank? }.to_a
  def cta_buttons = cta_links.to_h.reject { |label, url| label.blank? || url.blank? }.to_a

  # Minutes to read the story and its FAQs, at 200 words a minute.
  def reading_minutes
    words = body.to_plain_text.split.size + faq_entries.flatten.sum { _1.split.size }
    [ (words / 200.0).ceil, 1 ].max
  end

  # The guide this post links up to, only while it's live.
  def guide
    travel_tip if travel_tip&.live?
  end
end
