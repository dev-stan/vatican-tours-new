# A story in a newsletter issue: a blog post, with the title, label (e.g. "Florence · Art & exhibitions") and short
# summary the newsletter page shows for it. Blank ones fall back to the post's title and excerpt.
class NewsletterIssueStory < ApplicationRecord
  belongs_to :newsletter_issue
  belongs_to :blog_post

  validates :position, numericality: { only_integer: true }

  def display_title = title.presence || blog_post.title
  def display_summary = summary.presence || blog_post.excerpt

  # The post's author, or the company when it names none.
  def author = blog_post.author_name.presence || PostsHelper::SITE_NAME

  def to_s = display_title
end
