require "application_system_test_case"

# The region bar above the blog and Travel Advisor posts filters them in a Turbo frame that also redraws the bar.
class RegionFilterTest < ApplicationSystemTestCase
  setup { page.current_window.resize_to(800, 1000) } # narrow enough that the bar scrolls

  test "picking a region off to the right keeps the bar where it was" do
    visit blog_posts_path
    assert_equal 0, bar_scroll

    execute_script("document.querySelector('nav[aria-label=Regions] ul').scrollLeft = 10000")
    scrolled = bar_scroll
    assert_operator scrolled, :>, 0

    within("nav[aria-label=Regions]") { click_link "Sicily" }
    assert_selector "nav[aria-label=Regions] a[aria-current=page]", text: "Sicily"
    assert_text "No articles for Sicily yet"
    assert_current_path blog_posts_path(region: "sicily")
    assert_equal scrolled, bar_scroll
  end

  test "a page opened on a region scrolls its pill into view" do
    visit blog_posts_path(region: "sicily")
    assert_selector "nav[aria-label=Regions] a[aria-current=page]", text: "Sicily"
    assert_operator bar_scroll, :>, 0
  end

  private

  def bar_scroll = evaluate_script("document.querySelector('nav[aria-label=Regions] ul').scrollLeft").round
end
