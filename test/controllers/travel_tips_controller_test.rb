require "test_helper"

class TravelTipsControllerTest < ActionDispatch::IntegrationTest
  test "travel tips lists live guides" do
    get travel_tips_path
    assert_response :success

    assert_select "h1", /Travel Advisor/
    assert_select "nav[aria-label=Breadcrumb] [aria-current=page]", "Travel Advisor"
    assert_select "article", count: 1
    assert_select "h2", "Choose where you’re going"
    assert_select "nav[aria-label=Regions] a[href=?][data-turbo-frame=posts]", "/travel-tips?region=vatican-city", "Vatican City"
    assert_select "nav[aria-label=Regions] a[aria-current=page]", "All Italy"
    assert_select "article a[href=?]", travel_tip_path(travel_tips(:meet_the_pope))
    assert_select "header nav a[aria-current=page][href=?]", travel_tips_path
  end

  test "the region bar filters the guides" do
    get travel_tips_path(region: "vatican-city")
    assert_response :success
    assert_select "nav[aria-label=Regions] a[aria-current=page]", "Vatican City"
    assert_select "article", count: 1
    assert_select "link[rel=canonical][href=?]", travel_tips_url

    get travel_tips_path(region: "florence")
    assert_select "article", count: 0
    assert_select "p", /No guides for Florence yet/
    assert_select "a[href=?]", travel_tips_path, "See all guides"

    get travel_tips_path(region: "atlantis")
    assert_select "article", count: 1
  end

  test "a guide shows its story, booking buttons and live blog posts" do
    tip = travel_tips(:meet_the_pope)
    get travel_tip_path(tip)
    assert_response :success

    assert_select "title", tip.meta_title
    assert_select "meta[name=description][content=?]", tip.meta_description
    assert_select "link[rel=canonical][href=?]", travel_tip_url(tip)
    assert_select "h1", tip.title
    assert_select ".article-body h2", "The Wednesday General Audience"
    assert_select "nav[aria-label=Breadcrumb] a[href=?]", travel_tips_url, text: "Travel Advisor"

    assert_select "a[href=?]", tour_path(tours(:ancient_rome)), text: "Book Papal Audience Tickets & Assistance"
    assert_select "a[href=?]", tour_path(tours(:draft_tour)), count: 0

    assert_select "#more-heading"
    assert_select "article a[href=?]", blog_post_path(blog_posts(:papal_tickets))
    assert_select "article a[href=?]", blog_post_path(blog_posts(:future_post)), count: 0
  end

  test "booking buttons with hours show as numbered tour cards with a time bar" do
    tip = travel_tips(:meet_the_pope)
    promoted_tours(:guide_main).update!(label: "Vatican Museums", subtitle: "Museums & Sistine Chapel", hours: 2.5)
    tip.promoted_tours.create!(tour: tours(:food_tour), position: 3, label: "The Ultimate Full-Day Experience",
                               hours: 8, badge: "Most complete")
    get travel_tip_path(tip)
    assert_response :success

    assert_select "ol[aria-label=Tours] > li", count: 2
    assert_select "ol[aria-label=Tours] > li:first-child a[href=?]", tour_path(tours(:ancient_rome)) do
      assert_select "span", "Vatican Museums"
      assert_select "span", "Museums & Sistine Chapel"
      assert_select "span", "2.5"
      assert_select "span[style=?]", "width: 31.3%"
      assert_select "span", /View tour/
    end
    assert_select "ol[aria-label=Tours] > li:last-child a[href=?]", tour_path(tours(:food_tour)) do
      assert_select "span", "Most complete"
      assert_select "span", "8"
      assert_select "span[style=?]", "width: 100.0%"
    end
    assert_select "a[href=?]", tour_path(tours(:draft_tour)), count: 0
    assert_select "p", /Visiting times are indicative/
  end

  test "a guide describes itself to search engines" do
    get travel_tip_path(travel_tips(:meet_the_pope))
    article, breadcrumbs = JSON.parse(css_select("script[type='application/ld+json']").first.text)

    assert_equal "Article", article["@type"]
    assert_equal travel_tips(:meet_the_pope).title, article["headline"]
    assert_equal %w[Home Travel\ Advisor] << travel_tips(:meet_the_pope).title, breadcrumbs["itemListElement"].pluck("name")
  end

  test "drafts are not found" do
    get travel_tip_path(travel_tips(:draft_tip))
    assert_response :not_found
  end
end
