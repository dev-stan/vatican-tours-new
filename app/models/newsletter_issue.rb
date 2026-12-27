# An issue of Eye for Italy, the monthly newsletter, shown at /newsletter while it's the latest one published. Its
# stories are blog posts, in order; the first is featured.
class NewsletterIssue < ApplicationRecord
  has_many :stories, -> { order(:position, :id) }, class_name: "NewsletterIssueStory", dependent: :destroy,
                                                    inverse_of: :newsletter_issue

  enum :status, { draft: "draft", published: "published" }, validate: true

  validates :number, presence: true, uniqueness: true, numericality: { only_integer: true, greater_than: 0 }
  validates :month, presence: true

  normalizes :month, with: ->(date) { date.beginning_of_month }

  # The newest published issue.
  def self.current = published.order(number: :desc).first

  # Stories whose blog post is live, in order.
  def live_stories = stories.select { _1.blog_post&.live? }

  # "January 2027 · Issue #1"
  def edition = "#{month.strftime("%B %Y")} · Issue ##{number}"

  # Whether the first story still carries the Featured badge.
  def featured? = featured_until.present? && featured_until >= Date.current

  def to_s = edition
end
