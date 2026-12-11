require "test_helper"

# The tour browser partial (region tabs, tour-type chips, travellers picker, tour cards), lifted off the home page and
# kept for the region pages.
class ToursBrowserTest < ActionView::TestCase
  helper ToursHelper, MoneyHelper

  def render_browser(**locals)
    render partial: "tours/browser", locals: { tours: Tour.published.with_attached_photos.includes(:ticket_types).by_code, **locals }
  end

  test "shows a card for every tour it is given" do
    unpriced = Tour.create!(title: "Unpriced Tour", slug: "unpriced-tour", region: "Rome", duration_minutes: 90, status: "published")
    render_browser

    assert_select "article[data-tour-filter-target=card]", 3
    assert_select "article", text: /Unfinished Tour/, count: 0
    assert_select "article[data-categories=?]", [ "Private Tours", "Small Group", "Wheelchair", "With Kids" ].to_json, text: /Private\s*€390\s*\|\s*Group\s*€65/
    assert_select "article", text: /Trastevere Food Tour.*Private\s*€500/m
    assert_select "article", text: /1 hour 30 min.*#{unpriced.title}.*From\s*€100/m
    assert_no_match "★", rendered
  end

  test "every card links to its tour page with the party" do
    render_browser
    Tour.published.each do |tour|
      assert_select "article a[href=?]", tour_path(tour, guests: 1), text: tour.title
    end

    render_browser(guests: 3, children: 1)
    assert_select "article a[data-tour-link][href=?]", tour_path(tours(:ancient_rome), guests: 3, children: 1)
  end

  test "guests prices the cards for that group size" do
    render_browser(guests: 4)
    assert_select "[data-tour-filter-adults-value='4'][data-tour-filter-children-value='0']"
    assert_select "[data-tour-filter-target=travellersLabel]", "4 travellers"
    assert_select "article[data-prices=?]", { group: 6500, private: [ [ 8, 39000 ] ] }.to_json, text: /Private\s*€390\s*\|\s*Group\s*€260/

    # Too large for any private tier: Private says how many it takes.
    render_browser(guests: 10, children: 2)
    assert_select "[data-tour-filter-adults-value='8'][data-tour-filter-children-value='2']"
    assert_select "article", text: /Private\s*max 8\s*\|\s*Group\s*€650/
    assert_select "article", text: /Trastevere Food Tour.*Private\s*max 6/m
  end

  test "opens on the given region's tab; no tabs when regions is empty" do
    render_browser(region: "Rome Day Trips")
    assert_select "[data-tour-filter-region-value=?]", "Rome Day Trips"
    assert_select "button[data-region='Rome Day Trips'][aria-pressed=true][data-region-param=rome-day-trips]"
    assert_select "button[data-region][aria-pressed=true]", count: 1
    assert_select "button[data-tour-filter-target=category]", PagesController::CATEGORIES.size

    render_browser(region: "Rome", regions: [])
    assert_select "[data-tour-filter-target=tab]", 0
    assert_select "[data-tour-filter-region-value=Rome]"
  end
end
