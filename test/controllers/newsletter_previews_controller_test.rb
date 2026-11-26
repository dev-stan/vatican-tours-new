require "test_helper"

class NewsletterPreviewsControllerTest < ActionDispatch::IntegrationTest
  test "the newsletter preview is the bare email, uncached and kept out of search" do
    get newsletter_preview_path
    assert_response :success

    assert_select "header nav", count: 0
    assert_select "h1", /Italy Seen Up/
    assert_select "a", text: "Read the story", count: 11
    assert_equal "noindex, nofollow", response.headers["X-Robots-Tag"]
    assert_match "no-cache", response.headers["Cache-Control"]
  end

  test "images load from this site rather than another host" do
    get newsletter_preview_path

    assert_select "img", minimum: 1
    css_select("img").each { |img| assert_match %r{\A/assets/}, img["src"] }
  end
end
