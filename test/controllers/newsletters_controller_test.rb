require "test_helper"

class NewslettersControllerTest < ActionDispatch::IntegrationTest
  test "the newsletter page shows the sign-up and the current issue" do
    get newsletter_path
    assert_response :success

    assert_select "h1", "Eye for Italy"
    assert_select "nav[aria-label=Breadcrumb] [aria-current=page]", "Newsletter"
    assert_select "header nav a[aria-current=page][href=?]", newsletter_path
    assert_select "#newsletter-join-email[type=email][required]"
    assert_select "#newsletter-join-first-name[required]"
    assert_select "input#newsletter-join-country[type=text][required]"
    assert_select "#never-miss-heading", 0
    # The footer's sign-up shows here too.
    assert_select "#newsletter-heading"

    assert_select "#issue-heading ~ p", "January 2027 · Issue #1"
    assert_select "p", /Featured · Until/
    assert_select "h3", "Papal audience tickets, made easy"
    assert_select "p", "01 · Vatican · Planning ahead"
    assert_select "a[href=?]", blog_post_path(blog_posts(:papal_tickets)), text: /Read the full story/
  end

  test "the other stories are cards linking to their blog posts, with a read more" do
    get newsletter_path

    # The post dated in the future is left out; the untitled story falls back to its post's title and excerpt.
    assert_select "article h4", 1
    assert_select "article h4 a[href=?]", blog_post_path(blog_posts(:papal_tickets)), text: blog_posts(:papal_tickets).title
    assert_select "article p", blog_posts(:papal_tickets).excerpt
    assert_select "article p", /Read more/
    assert_select "article p", /\AVatican Tours Inc · \d+ min read\z/
    assert_select "figcaption", /Peter Zalewski/
  end

  test "the badge goes once the featured date has passed" do
    newsletter_issues(:january).update!(featured_until: Date.yesterday)
    get newsletter_path
    assert_select "p", text: /Featured · Until/, count: 0
  end

  test "drafts stay off the page, and with no issue it says one is coming" do
    NewsletterIssue.published.update_all(status: "draft")
    get newsletter_path
    assert_response :success
    assert_select "p", /The first issue is on its way/
    assert_select "#newsletter-join-email"
  end

  test "stories moved to the blog redirect there for good; retired ones lead to the newsletter" do
    get "/newsletter/venetian-lagoon-wineries"
    assert_redirected_to "/blog/venetian-lagoon-wineries"
    assert_response :moved_permanently

    get "/newsletter/gardens-fit-for-popes-and-cardinals"
    assert_redirected_to "/blog/papal-gardens-day-trips-from-rome"

    get "/newsletter/tenuta-vannulo-best-buffalo-mozzarella"
    assert_redirected_to "/blog/tenuta-vannulo-best-buffalo-mozzarella"

    get "/newsletter/caravaggio-in-rome"
    assert_redirected_to "/newsletter"
    assert_response :moved_permanently
  end
end
