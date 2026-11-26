# Shows the current email newsletter edition at /newsletter-preview. The view is a complete, self-contained email
# document, so it skips the site layout. It changes with every edition, so it isn't cached, and it stays out of search.
class NewsletterPreviewsController < ApplicationController
  def show
    expires_now
    response.headers["X-Robots-Tag"] = "noindex, nofollow"
    render layout: false
  end
end
