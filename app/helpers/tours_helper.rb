module ToursHelper
  # Shown on tour cards until a tour has ticket prices of its own.
  DEFAULT_PRICE_CENTS = 100_00

  # Tags as the home page category checkboxes label them. "Private Tours" and "Small Group" come from ticket types.
  TAG_CATEGORIES = {
    "self_guided" => "Self Guided", "with_kids" => "With Kids", "wheelchair" => "Wheelchair", "transfers" => "Transfers",
    "day_trip" => "Day Trips",     "cruises" => "Cruises", "food_and_cooking" => "Food and Cooking", "wine" => "Wine Tours", "active" => "Active"
  }.freeze

  # The pill text for each Tour badge. A badge is one of the tour's tags, so these are keyed by tag.
  BADGE_LABELS = {
    "wine" => "Wine Trip", "day_trip" => "Day Trip", "transfers" => "Transfer Tour", "wheelchair" => "Wheelchairs",
    "with_kids" => "Kids Friendly", "cruises" => "Cruise", "active" => "Active"
  }.freeze

  LANGUAGE_NAMES = { "en" => "English", "es" => "Spanish", "fr" => "French", "it" => "Italian", "de" => "German", "pt" => "Portuguese" }.freeze

  # Sets the --region (and, where the mockups fix one, --region-soft) CSS variables behind the `region` and `region-soft` colours (see application.css). Home page tour cards only.
  def region_style(tour)
    [ "--region: #{tour.region_color}", ("--region-soft: #{tour.region_soft_color}" if tour.region_soft_color) ].compact.join("; ")
  end

  # 180 => "3 hours", 150 => "2 hours 30 min"
  def tour_duration(tour)
    hours, minutes = tour.duration_minutes.divmod(60)
    [ (pluralize(hours, "hour") if hours.positive?), ("#{minutes} min" if minutes.positive?) ].compact.join(" ")
  end

  # One card price for a party of `guests`; see tour_card_prices.
  def tour_card_price(tour, label, kind, guests)
    if kind == "group"
      { label: label, kind: kind, price: euros(tour.starting_price_cents("group") * guests) }
    elsif (ticket = tour.private_ticket_for(guests))
      { label: label, kind: kind, price: euros(ticket.price_cents) }
    else
      { label: label, kind: kind, price: "max #{tour.private_tickets.last.max_guests}" }
    end
  end

  # "Private or Group", "Private", "Small Group", "Self-Guided"; nil until the tour has ticket types.
  def tour_format(tour)
    kinds = tour.offered_kinds
    if tour.tags.include?("self_guided") then "Self-Guided"
    elsif kinds.include?("private") && kinds.include?("group") then "Private or Group"
    elsif kinds.include?("private") then "Private"
    elsif kinds.include?("group") then "Small Group"
    end
  end

  def tour_price_label(tour)
    tour_format(tour) || "From"
  end

  def tour_price(tour)
    euros(tour.starting_price_cents || DEFAULT_PRICE_CENTS)
  end

  # The prices on a tour card for a party of `guests` (the home page's "Your Group Size"): Private and Group when the
  # tour sells both, else one. Group is the adult ticket times the party; Private is the tier the party fits. A pair
  # with a kind is repriced in the browser by the tour-filter controller from tour_card_price_data, so the two must agree.
  #   [{ label: "Private", kind: "private", price: "€420" }, { label: "Group", kind: "group", price: "€260" }]
  # A party too large for every private tier shows "max 8" in place of the Private price.
  def tour_card_prices(tour, guests = 1)
    if tour_format(tour) == "Private or Group"
      both = { "Private" => "private", "Group" => "group" }.filter_map do |label, kind|
        tour.starting_price_cents(kind) && tour_card_price(tour, label, kind, guests)
      end
      return both if both.size == 2
    end
    kinds = tour.offered_kinds
    if kinds.one? && tour.starting_price_cents(kinds.first)
      [ tour_card_price(tour, tour_price_label(tour), kinds.first, guests) ]
    else
      [ { label: tour_price_label(tour), kind: nil, price: tour_price(tour) } ]
    end
  end

  # What the tour-filter controller needs to reprice a card: the adult group ticket and the private tiers,
  # smallest first, as [max_guests, price_cents] (max_guests nil on a flat-priced private tour).
  def tour_card_price_data(tour)
    { group: tour.starting_price_cents("group"),
      private: tour.private_tickets.map { |ticket| [ ticket.max_guests, ticket.price_cents ] } }
  end

  def tour_categories(tour)
    kinds = tour.offered_kinds
    categories = []
    categories << "Private Tours" if kinds.include?("private")
    categories << "Small Group" if kinds.include?("group")
    categories + tour.tags.filter_map { |tag| TAG_CATEGORIES[tag] }
  end

  # "English, Spanish, or French"
  def tour_languages(tour)
    tour.languages.map { |code| LANGUAGE_NAMES.fetch(code, code) }
        .to_sentence(two_words_connector: " or ", last_word_connector: ", or ")
  end

  # "The Finer Details" on the tour page, one paragraph per blank-line-separated block.
  def tour_finer_details(tour)
    tour.finer_details.to_s.split(/\n{2,}/).map(&:strip).compact_blank
  end

  # The chips under the tour title: format (with group size), duration, guide languages, and whether entry is included.
  # Kept in step with the booking card and the FAQ, which read the same records.
  def tour_chips(tour, group_capacity: nil)
    kinds = tour.offered_kinds
    format =
      if tour.tags.include?("self_guided") then "Self-guided"
      elsif kinds.include?("group") && kinds.include?("private") then "Small group or private"
      elsif kinds.include?("group") then [ "Small group", ("up to #{group_capacity}" if group_capacity) ].compact.join(" · ")
      elsif kinds.include?("private") then "Private tour"
      end
    languages = tour.languages.map { |code| LANGUAGE_NAMES.fetch(code, code) }.join(" / ")
    entry = tour.inclusions.any? { |item| item.included && item.label.match?(/\b(entry|admission|tickets?)\b/i) && !item.label.match?(/train/i) }

    [ format, tour_duration(tour),
      ("#{tour.tags.include?("self_guided") ? "Languages" : "Live guide"}: #{languages}" if languages.present?),
      ("Entry tickets included" if entry) ].compact
  end

  # Five stars, the first `rating` (rounded) filled. Decorative: callers state the score in text.
  def star_rating(rating, size: 14)
    filled = rating.to_f.round
    tag.span(class: "inline-flex gap-px text-star", aria: { hidden: true }) do
      safe_join(5.times.map do |i|
        tag.svg(tag.path(d: "M8 1.2l2.1 4.3 4.7.7-3.4 3.3.8 4.7L8 12l-4.2 2.2.8-4.7L1.2 6.2l4.7-.7z"),
                width: size, height: size, viewBox: "0 0 16 16", fill: "currentColor",
                class: ("text-line" if i >= filled))
      end)
    end
  end

  # Title, search snippet, canonical, Open Graph and structured data (Product with reviews, BreadcrumbList, FAQPage).
  def tour_page_meta(tour, faqs:)
    description = tour.meta_description.presence || tour.subtitle.presence || tour.tagline
    description = description&.truncate(155, separator: " ")
    title = tour.meta_title.presence || "#{tour.title} — #{PostsHelper::SITE_NAME}"
    images = tour.photos.map { |photo| rails_blob_url(photo) }

    content_for :title, title
    content_for :description, description if description.present?
    content_for :head, tag.link(rel: "canonical", href: tour_url(tour))
    { "og:type" => "website", "og:site_name" => PostsHelper::SITE_NAME, "og:title" => title, "og:description" => description,
      "og:url" => tour_url(tour), "og:image" => images.first }.each do |property, content|
      content_for :head, tag.meta(property:, content:) if content.present?
    end
    content_for :head, tag.meta(name: "twitter:card", content: images.any? ? "summary_large_image" : "summary")
    content_for :head, tour_structured_data(tour, description, images, faqs)
  end

  def tour_breadcrumbs(tour)
    region_page = RegionPage.for_region(tour.region)
    [ [ "Home", root_url ], [ tour.region, region_page ? region_url(region_page) : root_url(anchor: "regions") ], [ tour.title, tour_url(tour) ] ]
  end

  private
    def tour_structured_data(tour, description, images, faqs)
      price = tour.starting_price_cents
      product = {
        "@context": "https://schema.org", "@type": "Product",
        name: tour.title, description: description.presence, image: images.presence, url: tour_url(tour),
        brand: { "@type": "Organization", name: PostsHelper::SITE_NAME },
        offers: ({ "@type": "Offer", price: format("%.2f", price / 100.0), priceCurrency: "EUR",
                   availability: "https://schema.org/InStock", url: tour_url(tour) } if price),
        aggregateRating: ({ "@type": "AggregateRating", ratingValue: tour.display_rating, reviewCount: tour.reviews.size,
                            bestRating: 5 } if tour.reviews.any?),
        review: tour.reviews.map do |review|
          { "@type": "Review", author: { "@type": "Person", name: review.author_name }, reviewBody: review.body,
            datePublished: review.reviewed_on&.iso8601, reviewRating: { "@type": "Rating", ratingValue: review.rating, bestRating: 5 } }.compact
        end.presence
      }.compact
      breadcrumbs = {
        "@context": "https://schema.org", "@type": "BreadcrumbList",
        itemListElement: tour_breadcrumbs(tour).each_with_index.map { |(name, url), i| { "@type": "ListItem", position: i + 1, name:, item: url } }
      }
      faq = ({
        "@context": "https://schema.org", "@type": "FAQPage",
        mainEntity: faqs.map { |item| { "@type": "Question", name: item.question, acceptedAnswer: { "@type": "Answer", text: item.answer } } }
      } if faqs.any?)
      # to_json escapes <, > and &, so the JSON can't close the script tag.
      tag.script([ product, breadcrumbs, faq ].compact.to_json.html_safe, type: "application/ld+json")
    end
end
