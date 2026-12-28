require "test_helper"

class RegionsControllerTest < ActionDispatch::IntegrationTest
  setup do
    @museums = Tour.create!(title: "Museums Tour", slug: "museums-tour", code: 101, region: "Vatican City", duration_minutes: 240, status: "published", tags: [ "self_guided" ])
    @gardens = Tour.create!(title: "Gardens Walk", slug: "gardens-walk", code: 108, region: "Vatican City", duration_minutes: 120, status: "published")
    @ungrouped = Tour.create!(title: "New Vatican Tour", slug: "new-vatican-tour", code: 199, region: "Vatican City", duration_minutes: 90, status: "published")
    Tour.create!(title: "Hidden Draft", slug: "hidden-draft", code: 102, region: "Vatican City", duration_minutes: 90, status: "draft")
    @museums.reviews.create!(author_name: "Ana", author_origin: "Lisbon", rating: 5, body: "Wonderful guide.")
  end

  test "the Vatican page lists every published tour in one grid, in group order, with the category bar" do
    get "/vatican-tours"
    assert_response :success

    assert_select "h1", "Vatican Tours"
    assert_select "[data-controller=tour-filter][data-tour-filter-region-value='Vatican City']"
    assert_select "button[data-tour-filter-target=category]", PagesController::CATEGORIES.size
    assert_select "[data-tour-filter-target=travellersButton]"
    assert_select "[data-tour-filter-target=group]", 0
    assert_select "#tours h3", text: "Vatican Museums & Sistine Chapel", count: 0
    titles = css_select("#tours article h3").map { _1.text.strip }
    assert_equal [ "Museums Tour", "Gardens Walk", "New Vatican Tour" ], titles
    assert_select "meta[name=robots]", 0
  end

  test "the earlier design at /vatican-tours/old lists the tours in titled groups" do
    get "/vatican-tours/old"
    assert_response :success

    assert_select "h1", "Vatican Tours"
    assert_select "[data-controller=tour-filter][data-tour-filter-region-value='Vatican City']"
    assert_select "button[data-tour-filter-target=category]", PagesController::CATEGORIES.size
    assert_select "[data-tour-filter-target=travellersButton]"
    assert_select "[data-tour-filter-target=group]", 3
    assert_select "[data-tour-filter-target=group][aria-label='Vatican Museums & Sistine Chapel'] article", text: /Museums Tour/
    assert_select "[data-tour-filter-target=group][aria-label='St Peter’s, the Scavi & the Gardens'] article", text: /Gardens Walk/
    assert_select "[data-tour-filter-target=group][aria-label='More Vatican City tours'] article", text: /New Vatican Tour/
    assert_select "article", text: /Hidden Draft/, count: 0
    assert_select "a[href='#tours']", "See all 3 Vatican tours"
    assert_select "link[rel=canonical][href=?]", region_url("vatican-tours")
    assert_select "meta[name=robots][content=noindex]"
  end

  test "reviews are real ones from the region's tours; the rating stays put between 4.5 and 4.8" do
    get "/vatican-tours"
    assert_select "#reviews figure", 1
    assert_select "#reviews blockquote", "Wonderful guide."

    rating = RegionPage.find("vatican-tours").rating
    assert_includes 4.5..4.8, rating
    assert_equal rating, RegionPage.find("vatican-tours").rating
    assert_select "#reviews", text: /#{rating}/
  end

  test "the region bar links All Italy and every region page, and marks the current one" do
    get "/vatican-tours"
    assert_select "nav[aria-label=Regions] a", RegionPage.all.size + 1
    assert_select "nav[aria-label=Regions] li:first-child a[href='/#tours']:not([aria-current])", "All Italy"
    assert_select "nav[aria-label=Regions] a[aria-current=page][href='/vatican-tours']", "Vatican City"
    assert_select "nav[aria-label=Regions] a[href='/naples-pompeii-amalfi-coast-tours']", "Naples, Pompeii & Amalfi Coast"
    assert_select "nav[aria-label=Regions] li span", 0
    assert_select "nav[aria-label=Regions]", text: /Emilia-Romagna/, count: 0
  end

  test "every region page has the tours and private planning banner" do
    get "/vatican-tours"
    assert_select "p", "Tours and private planning"
    assert_select "a[href='#tours']", /Browse all tours/
    assert_select "a[href=?]", plan_path, "Let’s start planning"
  end

  test "links to pages not written yet point nowhere" do
    get "/vatican-tours"
    assert_select "a[href='#']", minimum: 1
    assert_select "a[href=?]", "/blog/papal-audience-tickets", minimum: 1
  end

  test "an unknown region page is a 404" do
    get "/atlantis-tours"
    assert_response :not_found
  end

  test "every region on the home page has a page, and its card links there" do
    get root_path
    PagesController::REGIONS.excluding("All Regions").each do |region|
      page = RegionPage.for_region(region)
      assert page, "no region page for #{region}"
      assert_select "#regions a[data-region=?][href=?]", region, region_path(page)
    end
  end

  test "every region page and its grouped version render, with the region's published tours" do
    rome = tours(:ancient_rome)
    RegionPage.all.each do |page|
      [ region_path(page), grouped_region_path(page) ].each do |path|
        get path
        assert_response :success, path
        assert_select "h1", page[:title]
      end
    end

    get region_path("rome-tours")
    assert_select "#tours article a[href^=?]", tour_path(rome)
    assert_select "#tours article", text: /Unfinished Tour/, count: 0
  end

  test "day trips live at /day-trips-from-rome, with their own wording" do
    get "/day-trips-from-rome"
    assert_response :success
    assert_select "a[href='#tours']", /See all \d+ day trips/
    assert_select "a[href='/plan-your-trip/']", "Plan your trip"
  end

  test "stats without a figure are left out, and [label](path) copy becomes links" do
    Tour.create!(title: "Unpriced Lake Day", slug: "unpriced-lake-day", code: 1004, region: "Milan and Lake Como", duration_minutes: 480, status: "published")
    get "/milan-lake-como-tours"
    assert_select "ul[aria-label='At a glance'] li", 4
    assert_select "ul[aria-label='At a glance']", text: /From €/, count: 0
    assert_select "#tours a[href=?]", "/venice-tours", text: /Direct transfer to Milan/
  end

  test "a tour's breadcrumb leads to its region page" do
    get tour_path(@museums)
    assert_includes response.body, region_url("vatican-tours")
  end
end
