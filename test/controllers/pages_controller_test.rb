require "test_helper"

class PagesControllerTest < ActionDispatch::IntegrationTest
  test "home page shows a card for every published tour" do
    unpriced = Tour.create!(title: "Unpriced Tour", slug: "unpriced-tour", region: "Rome", duration_minutes: 90, status: "published")

    get root_path
    assert_response :success

    assert_select "article[data-tour-filter-target=card]", 3
    assert_select "article", text: /Unfinished Tour/, count: 0
    assert_select "article[data-categories=?]", [ "Private Tours", "Small Group", "Wheelchair", "With Kids" ].to_json, text: /Private\s*€390\s*\|\s*Group\s*€65/
    assert_select "article", text: /Trastevere Food Tour.*Private\s*€500/m
    assert_select "article", text: /1 hour 30 min.*#{unpriced.title}.*From\s*€100/m
    assert_no_match "★", response.body
  end

  test "?guests= prices the cards for that group size" do
    get root_path(guests: 4)
    assert_select "[data-tour-filter-adults-value='4'][data-tour-filter-children-value='0']"
    assert_select "[data-tour-filter-target=travellersLabel]", "4 travellers"
    ancient = "article[data-prices=?]"
    assert_select ancient, { group: 6500, private: [ [ 8, 39000 ] ] }.to_json, text: /Private\s*€390\s*\|\s*Group\s*€260/
    assert_select "article", text: /Trastevere Food Tour.*Private\s*€500/m

    # Too large for any private tier: Private says how many it takes.
    get root_path(guests: 10)
    assert_select "article", text: /Private\s*max 8\s*\|\s*Group\s*€650/
    assert_select "article", text: /Trastevere Food Tour.*Private\s*max 6/m

    # ?children= is part of the party, which always keeps one adult.
    get root_path(guests: 8, children: 2)
    assert_select "[data-tour-filter-adults-value='6'][data-tour-filter-children-value='2']"
    assert_select "[data-tour-filter-target=adultsCount]", "6"
    assert_select "[data-tour-filter-target=childrenCount]", "2"
    get root_path(guests: 3, children: 9)
    assert_select "[data-tour-filter-adults-value='1'][data-tour-filter-children-value='2']"

    get root_path(guests: 99)
    assert_select "[data-tour-filter-adults-value='20']"
    get root_path(guests: "lots")
    assert_select "[data-tour-filter-adults-value='1']"
  end

  test "every card links to its tour page" do
    get root_path

    Tour.published.each do |tour|
      assert_select "article a[href=?]", tour_path(tour, guests: 1), text: tour.title
    end
  end

  test "card links carry the travellers picker's party to the tour page" do
    get root_path(guests: 3, children: 1)
    assert_select "article a[data-tour-link][href=?]", tour_path(tours(:ancient_rome), guests: 3, children: 1)
  end

  test "?region= opens the home page on that region's tab" do
    get root_path(region: "rome-day-trips")
    assert_select "[data-tour-filter-region-value=?]", "Rome Day Trips"
    assert_select "button[data-region='Rome Day Trips'][aria-pressed=true]"
    assert_select "button[aria-pressed=true]", count: 1
    assert_select "[data-tour-filter-target=sectionTitle]", "Rome Day Trips"

    get root_path(region: "Tuscany")
    assert_select "button[data-region=Tuscany][aria-pressed=true][data-region-param=tuscany]"

    get root_path(region: "atlantis")
    assert_select "button[data-region='All Regions'][aria-pressed=true]"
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
