# Shared by the newsletter, blog and travel tips pages.
module PostsHelper
  SITE_NAME = "Vatican Tours Inc"
  SECTION_NAMES = { "NewsletterArticle" => "Newsletter", "BlogPost" => "Blog", "TravelTip" => "Travel Advisor" }.freeze

  # The section's name in breadcrumbs, e.g. "Travel Advisor".
  def post_section_name(post) = SECTION_NAMES.fetch(post.class.name)

  # Home / Section / Post, as [name, url] pairs; the last one is the current page. A blog post with a region has it
  # between the section and the post: Home / Blog / Venice / post.
  def post_breadcrumbs(post)
    region = [ post.region, blog_posts_url(region: post.region.parameterize) ] if post.is_a?(BlogPost) && post.region
    [ [ "Home", root_url ], [ post_section_name(post), polymorphic_url(post.class) ], region, [ post.title, polymorphic_url(post) ] ].compact
  end

  # The page title, search snippet, canonical link, share card (Open Graph and Twitter) and structured data
  # (Article or BlogPosting + BreadcrumbList) for a post page.
  def post_page_meta(post)
    description = post.meta_description.presence || post.excerpt
    title = post.meta_title.presence || "#{post.title} — #{SITE_NAME}"
    content_for :title, title
    content_for :description, description if description.present?
    content_for :head, tag.link(rel: "canonical", href: polymorphic_url(post))
    content_for :head, post_share_tags(post, title, description)
    content_for :head, post_structured_data(post, description)
  end

  private

  # What a link to the post shows when shared: title, description and the hero photo cropped to 1200×630.
  def post_share_tags(post, title, description)
    image = rails_representation_url(post.hero_image.variant(resize_to_fill: [ 1200, 630 ])) if post.hero_image.attached?
    alt = post.try(:hero_image_alt).presence
    tags = { "og:type" => "article", "og:site_name" => SITE_NAME, "og:title" => title, "og:description" => description,
             "og:url" => polymorphic_url(post), "og:image" => image, "og:image:width" => (1200 if image),
             "og:image:height" => (630 if image), "og:image:alt" => (alt if image),
             "article:published_time" => post.published_at.iso8601 }.compact_blank
             .map { |property, content| tag.meta(property:, content:) }
    tags += { "twitter:card" => image ? "summary_large_image" : "summary", "twitter:title" => title,
              "twitter:description" => description, "twitter:image" => image, "twitter:image:alt" => (alt if image) }
            .compact_blank.map { |name, content| tag.meta(name:, content:) }
    safe_join(tags, "\n")
  end

  def post_structured_data(post, description)
    publisher = { "@type": "Organization", name: SITE_NAME, url: root_url }
    # A blog post's own author, when it names one; otherwise the company.
    author = post.try(:author_name).presence&.then do |name|
      { "@type": "Person", name:, description: post.author_role.presence }.compact
    end
    article = {
      "@context": "https://schema.org", "@type": post.is_a?(BlogPost) ? "BlogPosting" : "Article",
      headline: post.title, description: description.presence,
      image: (rails_blob_url(post.hero_image) if post.hero_image.attached?),
      datePublished: post.published_at.iso8601, dateModified: post.updated_at.iso8601,
      mainEntityOfPage: polymorphic_url(post), author: author || publisher, publisher:
    }.compact
    breadcrumbs = {
      "@context": "https://schema.org", "@type": "BreadcrumbList",
      itemListElement: post_breadcrumbs(post).each_with_index.map { |(name, url), i| { "@type": "ListItem", position: i + 1, name:, item: url } }
    }
    faqs = post.try(:faq_entries).presence&.then do |entries|
      { "@context": "https://schema.org", "@type": "FAQPage",
        mainEntity: entries.map { |q, a| { "@type": "Question", name: q, acceptedAnswer: { "@type": "Answer", text: a } } } }
    end
    # to_json escapes <, > and &, so the JSON can't close the script tag.
    tag.script([ article, breadcrumbs, faqs ].compact.to_json.html_safe, type: "application/ld+json")
  end
end
