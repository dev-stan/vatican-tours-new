# /sitemap.xml: every indexable page. Thank-you and booking pages, and the /old region layouts, stay out.
class SitemapsController < ApplicationController
  def show
    @urls = [ root_url, plan_url, about_url, contact_url, travel_tips_url, blog_posts_url, newsletter_articles_url ]
    @urls += RegionPage.all.map { region_url(_1) }
    @urls += Tour.published.order(:slug).map { tour_url(_1) }
    @urls += TravelTip.live.map { travel_tip_url(_1) }
    @urls += BlogPost.live.map { blog_post_url(_1) }
    @urls += NewsletterArticle.live.map { newsletter_article_url(_1) }
  end
end
