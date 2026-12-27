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

  test "the trip planning page lives at one address, with the slash" do
    assert_equal "/plan-your-trip/", plan_path
    get "/plan-your-trip"
    assert_redirected_to "http://www.example.com/plan-your-trip/"
    assert_response :moved_permanently
    get "/plan-your-trip?utm_source=newsletter"
    assert_redirected_to "http://www.example.com/plan-your-trip/?utm_source=newsletter"
  end

  test "trip planning page: one h1, canonical, breadcrumbs and no rating markup" do
    get plan_path
    assert_response :success
    assert_select "title", "Plan Your Italy Trip | Custom Itineraries by Local Planners | Vatican Tours Inc"
    assert_select "h1", 1
    assert_select "h1", "Plan your trip to Italy, tailored for you"
    assert_select "h1 em", "for you"
    assert_select "link[rel=canonical][href=?]", plan_url
    assert_select "meta[name=robots]", 0
    %w[og:title og:description og:url og:image].each { assert_select "meta[property=?]", _1 }
    assert_select "nav[aria-label=Breadcrumb] a[href=?]", root_path, "Home"
    assert_select "script[type='application/ld+json']", text: /BreadcrumbList/
    assert_select "script[type='application/ld+json']", text: /TravelAgency/
    assert_no_match(/AggregateRating|"Review"/, response.body)
    assert_select "img[fetchpriority=high][width][height]:not([loading=lazy])", 1
  end

  test "trip planning page: buttons are links to the form, WhatsApp and the reviews" do
    get plan_path
    assert_select "a[href='#tell-us']", text: "Start planning"
    %w[Book\ my\ free\ call Choose\ day-by-day Choose\ full\ planning].each { assert_select "a[href='#tell-us']", text: /#{_1}/ }
    assert_select "a[href='https://wa.me/393344386561'][data-analytics-event-param=whatsapp_click]", 2
    assert_select "a[href='#reviews']", 2
    assert_select "section#reviews h2", "What travellers say"
    assert_select "a[href=?] h3", region_path("day-trips-from-rome"), "Day trips"
    assert_select "h2", "Planning FAQ"
    assert_select "h3", "What if I cancel?"
  end

  test "trip planning form has a label for every field" do
    get plan_path
    assert_select "section#tell-us h2", "Tell us about your trip"
    assert_select "#tell-us form[action=?]", trip_requests_path
    css_select("#tell-us form input:not([type=hidden]):not([type=submit]), #tell-us form textarea").each do |field|
      assert_select "#tell-us label[for=?]", field["id"]
    end
  end

  test "Plan your trip is in the header and the footer" do
    get root_path
    assert_select "header nav a[href=?]", plan_path, "Plan your trip"
    assert_select "footer a[href=?]", plan_path, "Plan your trip"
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
      assert_select "header nav a[href=?]", newsletter_path
      assert_select "header nav a[href=?]", blog_posts_path
      assert_select "footer a[href=?]", travel_tips_path
      assert_select "footer a[href=?]", blog_posts_path
      assert_select "header nav a[href=?]", about_path
      assert_select "header nav a[href=?]", contact_path
      assert_select "header nav a[href=?]", privacy_path, count: 0
      assert_select "footer a[href=?]", about_path
      assert_select "footer a[href=?]", contact_path
      assert_select "footer a[href=?]", privacy_path
      assert_select "footer input#newsletter-first-name[required]"
      assert_select "footer input#newsletter-country[type=text][required]"
      assert_select "footer input#newsletter-email[type=email][required]"
    end
  end

  test "the current page is marked in the header" do
    get about_path
    assert_select "header nav a[aria-current=page][href=?]", about_path
    assert_select "header nav a[aria-current=page]", count: 1
  end
end
