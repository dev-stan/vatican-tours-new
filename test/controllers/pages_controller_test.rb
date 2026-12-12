require "test_helper"

class PagesControllerTest < ActionDispatch::IntegrationTest
  test "home page is a hub of region cards" do
    get root_path
    assert_response :success

    regions = PagesController::REGIONS.excluding("All Regions") + PagesController::UPCOMING_REGIONS.keys
    assert_select "#regions li", regions.size
    assert_select "#regions li:first-child h3", "Vatican City"
    assert_select "#regions h3", PagesController::FEATURES["All Regions"].size + regions.size
    regions.each { assert_select "#regions [data-region=?] h3", _1, text: _1 }
    assert_select "#regions [data-region=Rome][style*=?]", Tour::REGION_COLORS["Rome"]
  end

  test "region cards count published tours and flag empty regions" do
    get root_path
    assert_select "[data-region=Rome]", text: /2 tours/
    assert_select "[data-region=Sicily]", text: /Coming soon/
  end

  test "upcoming regions get a coming-soon card after their neighbour, linking nowhere yet" do
    get root_path
    names = css_select("ul#tours li [data-region]").map { _1["data-region"] }
    assert_equal "Emilia-Romagna and Bologna", names[names.index("Umbria") + 1]
    assert_select "ul#tours div[data-region=?]", "Emilia-Romagna and Bologna", text: /Coming soon/
  end

  test "home page no longer has the tour browser" do
    get root_path
    assert_select "[data-controller=tour-filter]", 0
    assert_select "article[data-tour-filter-target=card]", 0
  end

  test "home banner scrolls to the tours and links to trip planning" do
    get root_path
    assert_select "#regions a[href='#tours']", text: /Browse all tours/
    assert_select "#regions a[href=?]", plan_path, text: /start planning/
    assert_select "ul#tours li", PagesController::REGIONS.size - 1 + PagesController::UPCOMING_REGIONS.size
  end

  test "trip planning page pushes visitors to get in touch" do
    get plan_path
    assert_response :success
    assert_select "h1", /Made to Measure/
    assert_select "a[href='#start']"
    assert_select "#start form[action=?]", contact_path
    assert_select "#start a[href^='https://wa.me/']"
    assert_select "#start a[href^='mailto:']"
    assert_select "header nav a[href=?]", plan_path, count: 0
  end

  test "about and privacy pages render" do
    get about_path
    assert_response :success
    assert_select "h1", /People Who Live Here/

    get privacy_path
    assert_response :success
    assert_select "h1", /Privacy/
  end

  test "header links to about and contact; footer also links to privacy" do
    [ root_path, about_path, privacy_path, contact_path, tour_path(tours(:ancient_rome)) ].each do |path|
      get path
      assert_select "header nav a[href=?]", travel_tips_path
      assert_select "header nav a[href=?]", newsletter_articles_path
      assert_select "header nav a[href=?]", blog_posts_path
      assert_select "footer a[href=?]", travel_tips_path
      assert_select "footer a[href=?]", blog_posts_path
      assert_select "header nav a[href=?]", about_path
      assert_select "header nav a[href=?]", contact_path
      assert_select "header nav a[href=?]", privacy_path, count: 0
      assert_select "footer a[href=?]", about_path
      assert_select "footer a[href=?]", contact_path
      assert_select "footer a[href=?]", privacy_path
    end
  end

  test "the current page is marked in the header" do
    get about_path
    assert_select "header nav a[aria-current=page][href=?]", about_path
    assert_select "header nav a[aria-current=page]", count: 1
  end
end
