require "test_helper"

class BlogPostsControllerTest < ActionDispatch::IntegrationTest
  test "the blog lists live posts" do
    get blog_posts_path
    assert_response :success

    assert_select "h1", /Blog/
    assert_select "article", count: 1
    assert_select "article a[href=?]", blog_post_path(blog_posts(:papal_tickets))
    assert_select "nav[aria-label=Breadcrumb] li", count: 3 # Home, the slash, Blog
    assert_select "nav[aria-label=Breadcrumb] li", text: /\A\s*\z/, count: 0
  end

  test "the blog's region bar filters its posts" do
    get blog_posts_path
    assert_select "h2", "Choose where you’re going"
    assert_select "nav[aria-label=Regions] a[aria-current=page]", "All Italy"
    assert_select "nav[aria-label=Regions] a[href=?][data-turbo-frame=posts]", "/blog?region=vatican-city", "Vatican City"
    assert_select "link[rel=canonical][href=?]", blog_posts_url

    get blog_posts_path(region: "vatican-city")
    assert_select "nav[aria-label=Regions] a[aria-current=page]", "Vatican City"
    assert_select "article", count: 1

    get blog_posts_path(region: "sicily")
    assert_select "article", count: 0
    assert_select "p", /No articles for Sicily yet/
    assert_select "a[href=?]", blog_posts_path, "See all articles"
  end

  test "a post shows its story, booking button and links up to its guide" do
    post = blog_posts(:papal_tickets)
    get blog_post_path(post)
    assert_response :success

    assert_select "title", "#{post.title} — Vatican Tours Inc"
    assert_select "meta[name=description][content=?]", post.excerpt
    assert_select ".article-body h2", "What a papal audience ticket gets you"
    assert_select "a[href=?]", tour_path(tours(:ancient_rome)), text: "Book #{tours(:ancient_rome).title}"
    assert_select "p", /Want the bigger picture\?/ do
      assert_select "a[href=?]", travel_tip_path(travel_tips(:meet_the_pope)), travel_tips(:meet_the_pope).title
    end
    assert_select "header p a[href=?]", blog_posts_path(region: "vatican-city"), "Vatican City"
    assert_select "header p", /1 min read/
    assert_select "#post-newsletter-heading", "Stay close to Italy"
    assert_select "#faq-heading", count: 0
    assert_select "#cta-heading", count: 0
  end

  test "a post's story keeps its comparison tables" do
    post = blog_posts(:papal_tickets)
    post.update!(body: %(<div class="table-scroll"><table><thead><tr><th scope="col">Tour</th></tr></thead>) +
                       %(<tbody><tr><td>Pompeii + Oplontis</td></tr></tbody></table></div>))
    get blog_post_path(post)

    assert_select ".article-body .table-scroll table" do
      assert_select "th[scope=col]", "Tour"
      assert_select "tbody td", "Pompeii + Oplontis"
    end
  end

  test "a post's topics, FAQs, call to action, newsletter box and footnote" do
    post = blog_posts(:papal_tickets)
    post.update!(topics: "Papal audience, Planning ahead", hero_image_caption: "St. Peter's Square.",
                 faqs: { "Are tickets free?" => "Yes.", "Blank answer" => "" },
                 cta_heading: "Let us handle your tickets", cta_text: "Skip the paperwork.",
                 cta_links: { "Book tickets" => "/tours/x", "See the VIP service" => "/contact" },
                 newsletter_heading: "Be first to hear", footnote: "We are independent.")
    get blog_post_path(post)

    assert_select "header p", /Vatican City · Papal audience · Planning ahead/
    assert_select "#faq-heading", "Frequently asked questions"
    assert_select "dl dt", count: 1, text: "Are tickets free?"
    assert_select "#cta-heading", "Let us handle your tickets"
    assert_select "a[href='/tours/x'].bg-white", "Book tickets"
    assert_select "a[href='/contact'].border", "See the VIP service"
    # The call to action stands in for the booking buttons
    assert_select "a[href=?]", tour_path(tours(:ancient_rome)), count: 0
    assert_select "#post-newsletter-heading", "Be first to hear"
    assert_select "p", "We are independent."

    faq = JSON.parse(css_select("script[type='application/ld+json']").first.text).find { _1["@type"] == "FAQPage" }
    assert_equal [ "Are tickets free?" ], faq["mainEntity"].map { _1["name"] }
  end

  test "a post whose guide isn't live doesn't link to it" do
    blog_posts(:papal_tickets).update!(travel_tip: travel_tips(:draft_tip))

    get blog_post_path(blog_posts(:papal_tickets))
    assert_select "p", text: /Want the bigger picture/, count: 0
  end

  test "a post's byline, share card and structured data" do
    post = blog_posts(:papal_tickets)
    post.update!(author_name: "Bianca Foscari", author_role: "a licensed guide in Venice",
                 meta_title: "Papal tickets | Vatican Tours Inc", cta_heading: "Let us help")
    get blog_post_path(post)

    assert_select "header p", /By Bianca Foscari, a licensed guide in Venice/
    assert_select "header p time[datetime]"
    assert_select "h1", count: 1
    # The boxes after the story aren't sections of it
    assert_select "h3#cta-heading", "Let us help"
    assert_select "h3#post-newsletter-heading"
    assert_select "meta[property='og:title'][content=?]", "Papal tickets | Vatican Tours Inc"
    assert_select "meta[property='og:url'][content=?]", blog_post_url(post)
    assert_select "meta[name='twitter:card']"

    data = JSON.parse(css_select("script[type='application/ld+json']").first.text)
    article = data.find { _1["@type"] == "BlogPosting" }
    assert_equal({ "@type" => "Person", "name" => "Bianca Foscari", "description" => "a licensed guide in Venice" }, article["author"])
    crumbs = data.find { _1["@type"] == "BreadcrumbList" }["itemListElement"]
    assert_equal [ "Home", "Blog", "Vatican City", post.title ], crumbs.map { _1["name"] }
    assert_equal blog_posts_url(region: "vatican-city"), crumbs[2]["item"]
  end

  test "a post without an author is by the company" do
    get blog_post_path(blog_posts(:papal_tickets))
    assert_select "header p", text: /By /, count: 0
    article = JSON.parse(css_select("script[type='application/ld+json']").first.text).find { _1["@type"] == "BlogPosting" }
    assert_equal "Organization", article.dig("author", "@type")
  end

  test "future posts are not found" do
    get blog_post_path(blog_posts(:future_post))
    assert_response :not_found
  end
end
