# /newsletter: Eye for Italy, the monthly newsletter, with its sign-up and the current issue's stories (blog posts).
class NewslettersController < ApplicationController
  def show
    @issue = NewsletterIssue.published.order(number: :desc)
                            .includes(stories: { blog_post: [ :rich_text_body, { hero_image_attachment: :blob } ] }).first
    @stories = @issue&.live_stories.to_a
  end
end
