require "test_helper"

class ToursControllerTest < ActionDispatch::IntegrationTest
  test "tour page hands the booking card its tickets and bookable departures" do
    get tour_path(tours(:ancient_rome))
    assert_response :success

    options = JSON.parse(css_select("[data-controller=booking]").first["data-booking-options-value"])
    assert_equal [ "Age 18+", "Age 6–17", "Age 0–5" ], options["guests"].map { |ticket| ticket["ages"] }
    assert_equal [ 390_00 ], options["private"]["tiers"].map { |tier| tier["price_cents"] }

    departure_ids = options["group"]["departures"].values.flatten.map { |departure| departure["id"] }
    assert_includes departure_ids, departures(:group_open).id
    assert_not_includes departure_ids, departures(:private_open).id
    assert_not_includes departure_ids, departures(:group_closed).id
    assert_not_includes departure_ids, departures(:group_tomorrow_within_cutoff).id
    assert_not_includes departure_ids, departures(:food_private_open).id
  end

  test "private tours offer every day from the booking cutoff to a year ahead, with no set start times" do
    travel_to Time.zone.local(2026, 12, 15, 15, 30) do
      get tour_path(tours(:ancient_rome))
    end

    options = JSON.parse(css_select("[data-controller=booking]").first["data-booking-options-value"])
    assert_equal tours(:ancient_rome).id, options["tour_id"]
    assert_equal [ "2026-12-16", "2027-12-15", "2026-12-16T15:30" ], options["private"].values_at("first_date", "last_date", "earliest")
    assert_nil options["private"]["departures"]
    assert_select "#time-label", "Choose your starting time"
    assert_select "button[aria-controls=booking-times][aria-haspopup=listbox]"
  end

  test "tour page shows the tour's own content" do
    tour = tours(:ancient_rome)
    tour.update!(finer_details: "First detail.\n\nSecond detail.", tagline: "Two Thousand Years")
    tour.inclusions.create!(label: "Licensed guide", included: true)
    tour.inclusions.create!(label: "Priority entry to the Colosseum", included: true)
    tour.inclusions.create!(label: "Hotel pickup", included: false)
    tour.tour_facts.create!(label: "Bring ID", body: "Tickets are checked at the gate.")

    get tour_path(tour)

    assert_select "title", "Ancient Rome Walking Tour — Vatican Tours Inc"
    assert_select "h1", "Ancient Rome Walking Tour: Skip the Colosseum queue."
    assert_select "h1 span.block", "Skip the Colosseum queue."
    assert_select "nav[aria-label=Breadcrumb] li[aria-current=page]", "Ancient Rome Walking Tour"
    assert_select "ul[aria-label='Tour at a glance'] li", /Small group or private/
    assert_select "ul[aria-label='Tour at a glance'] li", "3 hours"
    assert_select "ul[aria-label='Tour at a glance'] li", "Live guide: English"
    assert_select "ul[aria-label='Tour at a glance'] li", "Entry tickets included"
    assert_select "#details-heading ~ div p", 2
    assert_select "#included-heading ~ ul li", 2
    assert_select "#excluded-heading ~ ul li", "Hotel pickup"
    assert_select "dt", "Bring ID"
  end

  test "tour page shows the route and every answered FAQ as a heading" do
    tour = tours(:ancient_rome)
    tour.route_stops.create!(title: "Behind the walls", body: "Gravel paths and umbrella pines.", position: 0)
    tour.route_stops.create!(title: "The dome from the garden", position: 1)
    tour.tour_faqs.create!(question: "Is this tour private?", answer: "Yes.\n\nOnly your group.", position: 0)
    tour.tour_faqs.create!(question: "How much does it cost?", position: 1)

    get tour_path(tour)

    assert_select "#route-heading ~ ol li", 2
    assert_select "#route-heading ~ ol h3", /Behind the walls/
    assert_select "#route-heading ~ ol p", "Gravel paths and umbrella pines."
    assert_select "#faq-heading ~ div h3", 1
    assert_select "#faq-heading ~ div h3", "Is this tour private?"
    assert_select "#faq-heading ~ div p", 2

    faq = structured_data.find { |item| item["@type"] == "FAQPage" }
    assert_equal [ "Is this tour private?" ], faq["mainEntity"].map { |question| question["name"] }
  end

  test "tour page shows reviews with the rating summary, a quote by the booking button and the schema" do
    tour = tours(:ancient_rome)
    tour.reviews.create!(author_name: "Luke & Ann", author_origin: "Chicago, USA", rating: 5, body: "A hidden gem.",
                         reviewed_on: Date.new(2026, 10, 1), position: 0)
    3.times { |i| tour.reviews.create!(author_name: "Guest #{i}", rating: 4, body: "Lovely.", position: i + 1) }

    get tour_path(tour)

    assert_select "a[href='#reviews']", "4 traveller reviews"
    assert_select "#reviews figure", 3
    assert_select "#reviews figcaption", "Luke & Ann · Chicago, USA"
    assert_select "#reviews p", /from 4 reviews/
    assert_select "#reviews button", 0
    assert_select "aside figure blockquote", "“A hidden gem.”"

    product = structured_data.find { |item| item["@type"] == "Product" }
    assert_equal 4.3, product.dig("aggregateRating", "ratingValue")
    assert_equal 4, product.dig("aggregateRating", "reviewCount")
    assert_equal 4, product["review"].size
    assert_equal "EUR", product.dig("offers", "priceCurrency")
  end

  test "tour page links to live further-reading articles, in order" do
    tour = tours(:ancient_rome)
    tour.planning_articles.create!(article: blog_posts(:papal_tickets), position: 1)
    tour.planning_articles.create!(article: travel_tips(:meet_the_pope), position: 0)
    tour.planning_articles.create!(article: travel_tips(:draft_tip), position: 2)

    get tour_path(tour)

    assert_select "#further-heading", "Further reading"
    assert_select "#further-heading ~ div a", 2
    assert_select "#further-heading ~ div a:first-child[href=?]", travel_tip_path(travel_tips(:meet_the_pope)), text: /Read further/
    assert_select "#further-heading ~ div a[href=?]", blog_post_path(blog_posts(:papal_tickets)), text: /Read further/
  end

  test "further reading can link to a live newsletter article" do
    tour = tours(:ancient_rome)
    tour.planning_articles.create!(article: newsletter_articles(:lagoon_wineries))
    tour.planning_articles.create!(article: newsletter_articles(:draft_story))

    get tour_path(tour)

    assert_select "#further-heading ~ div a", 1
    assert_select "#further-heading ~ div a[href=?]", newsletter_article_path(newsletter_articles(:lagoon_wineries))
  end

  test "tour page uses one accent colour: a plain header and no region colour" do
    get tour_path(tours(:ancient_rome))

    assert_select "header.bg-white nav a[href=?]", contact_path
    assert_select "header .bg-navy", 0
    assert_select "[style*='--region']", 0
  end

  test "tour page carries its search snippet, canonical link, Open Graph tags and breadcrumbs schema" do
    tour = tours(:ancient_rome)
    tour.update!(meta_title: "Ancient Rome Tour with Colosseum Entry", meta_description: "Skip the line.")

    get tour_path(tour)

    assert_select "title", "Ancient Rome Tour with Colosseum Entry"
    assert_select "meta[name=description][content=?]", "Skip the line."
    assert_select "link[rel=canonical][href=?]", tour_url(tour)
    assert_select "meta[property='og:title'][content=?]", "Ancient Rome Tour with Colosseum Entry"
    assert_select "meta[property='og:url'][content=?]", tour_url(tour)

    breadcrumbs = structured_data.find { |item| item["@type"] == "BreadcrumbList" }
    assert_equal [ "Home", "Rome", "Ancient Rome Walking Tour" ], breadcrumbs["itemListElement"].map { |item| item["name"] }
  end

  test "tour page leaves out empty sections" do
    tour = tours(:ancient_rome)
    tour.tour_faqs.create!(question: "Unanswered?")

    get tour_path(tour)

    assert_response :success
    assert_select "#route-heading", 0
    assert_select "#faq-heading", 0
    assert_select "#reviews", 0
    assert_select "#plan-heading", 0
    assert_select "a[href='#reviews']", 0
    assert_not structured_data.any? { |item| item["@type"] == "FAQPage" }
  end

  test "the booking card starts with the party picked on the home page, within bounds" do
    get tour_path(tours(:ancient_rome), guests: 3, children: 1)
    options = JSON.parse(css_select("[data-controller=booking]").first["data-booking-options-value"])
    assert_equal({ "guests" => 3, "children" => 1 }, options["party"])

    get tour_path(tours(:ancient_rome), guests: 99, children: 200)
    options = JSON.parse(css_select("[data-controller=booking]").first["data-booking-options-value"])
    assert_equal({ "guests" => 20, "children" => 19 }, options["party"])

    get tour_path(tours(:ancient_rome))
    options = JSON.parse(css_select("[data-controller=booking]").first["data-booking-options-value"])
    assert_nil options["party"]
  end

  test "private-only tours sell private tours priced by party size, without the group option" do
    tour = tours(:food_tour)
    tour.ticket_types.delete_all
    [ 380_00, 400_00, 420_00 ].each.with_index(1) do |price_cents, guests|
      tour.ticket_types.create!(kind: "private", name: "Private, #{guests} guests", max_guests: guests, price_cents:, position: guests)
    end

    get tour_path(tour)

    assert_response :success
    options = JSON.parse(css_select("[data-controller=booking]").first["data-booking-options-value"])
    assert_nil options["group"]
    assert_equal [ [ 1, 380_00 ], [ 2, 400_00 ], [ 3, 420_00 ] ], options["private"]["tiers"].map { |tier| tier.values_at("max_guests", "price_cents") }
    assert_equal 3, options["private"]["max_guests"]
    assert_equal [ "Guest" ], options["guests"].map { |guest| guest["name"] }
    assert_select "[data-booking-target=mode]", 0
  end

  test "tours without prices show no booking card" do
    tours(:food_tour).ticket_types.delete_all
    get tour_path(tours(:food_tour))

    assert_response :success
    assert_select "[data-controller=booking]", 0
    assert_select "aside", 0
    # Sections without content are left out.
    assert_select "#details-heading", 0
  end

  test "unknown and draft tours are not found" do
    get tour_path("no-such-tour")
    assert_response :not_found

    get tour_path(tours(:draft_tour))
    assert_response :not_found
  end

  test "thank-you page shows the booking" do
    booking = bookings(:confirmed)
    get booked_tour_path(booking.tour, booking.signed_id(purpose: :confirmation))

    assert_response :success
    assert_match booking.reference, response.body
    assert_match "2 adults and 1 child", response.body
    assert_match "€175", response.body
    assert_select "#ticket-heading a[href=?]", tour_path(booking.tour), text: booking.tour.title
  end

  test "thank-you page follows the booking status" do
    booking = bookings(:confirmed)
    path = booked_tour_path(booking.tour, booking.signed_id(purpose: :confirmation))

    booking.pending!
    get path
    assert_select "title", /Booking Request Received/
    assert_match "Not yet confirmed", response.body
    assert_match "within 12 hours", response.body
    assert_select "span", "Awaiting confirmation"

    booking.confirmed!
    get path
    assert_select "title", /Booking Confirmed/
    assert_select "span", "Confirmed"
    assert_select "h3", "Place confirmed"
    assert_no_match "within 12 hours", response.body

    booking.cancelled!
    get path
    assert_select "title", /Booking Cancelled/
    assert_select "span", "Cancelled"
    assert_select "a[href=?]", tour_path(booking.tour), text: "Choose another date"
    assert_select "#status-heading", 0
  end

  test "thank-you page needs a valid token for that tour" do
    booking = bookings(:confirmed)

    get booked_tour_path(booking.tour, booking.reference)
    assert_redirected_to tour_path(booking.tour)

    get booked_tour_path(booking.tour, booking.signed_id(purpose: :other))
    assert_redirected_to tour_path(booking.tour)

    get booked_tour_path(tours(:food_tour), booking.signed_id(purpose: :confirmation))
    assert_redirected_to tour_path(tours(:food_tour))
  end

  private
    def structured_data
      JSON.parse(css_select("script[type='application/ld+json']").first.text)
    end
end
