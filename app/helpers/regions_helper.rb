module RegionsHelper
  # "[label](/path)" inside region page copy; "(null)" or "()" is a page not written yet.
  TEXT_LINK = /\[([^\]]+)\]\(([^)\s]*)\)/

  # The lowest starting price across the region's tours ("€45"), ignoring tours not priced yet; nil when none are.
  def region_from_price(tours)
    cents = tours.filter_map { _1.starting_price_cents.to_i.nonzero? }.min
    euros(cents) if cents
  end

  # "2 to 6 hours", "1.5 to 8 hours", "3 hours" when every tour runs as long.
  def region_hours(tours)
    return if tours.empty?

    hours = tours.map { (_1.duration_minutes / 60.0).round(1) }.minmax.map { _1 % 1 == 0 ? _1.to_i : _1 }.uniq
    "#{hours.join(" to ")} #{hours.last == 1 ? "hour" : "hours"}"
  end

  # The figures region page copy can use: "%{count} tours", "From %{from_price}", "%{hours}".
  def region_figures(tours)
    { count: tours.size, from_price: region_from_price(tours), hours: region_hours(tours)&.upcase_first }
  end

  # Fills in a region page string's figures; nil when it needs one the tours can't give (no prices yet).
  def region_fill(text, figures)
    used = text.to_s.scan(/%\{(\w+)\}/).flatten.map(&:to_sym)
    return if used.any? { figures[_1].nil? }

    format(text.to_s, **figures)
  end

  # The "At a glance" band: [value, note] pairs, leaving out any whose figure isn't known.
  def region_stats(page, figures)
    page.fetch(:stats, []).filter_map do |stat|
      value = region_fill(stat[:value], figures)
      [ value, stat[:note] ] if value
    end
  end

  # Region page copy with its [label](/path) links made real.
  def region_text(text, link_class: "underline decoration-1 underline-offset-4 hover:text-navy")
    safe_join(text.to_s.split(TEXT_LINK).each_slice(3).flat_map do |before, label, href|
      [ before, (link_to(label, region_page_href(href), class: link_class) if label) ]
    end.compact)
  end

  # The region bar atop each region page: "All Italy" (the home page's region cards) first, then [label, path] for
  # every region with a page, in the home page's order. Upcoming regions, with no page yet, are left out.
  # Given a block, each region links where the block says instead (it gets the region's name), and "All Italy" to
  # `all_path`: the Travel Advisor uses that to filter its guides.
  def region_nav(all_path = root_path(anchor: "tours"))
    regions = PagesController.display_regions.filter_map do |name|
      page = RegionPage.for_region(name)
      [ name.gsub(" and ", " & "), block_given? ? yield(name) : region_path(page) ] if page
    end
    [ [ "All Italy", all_path ], *regions ]
  end

  # A region page link; one not written yet (null or empty in the page's file) points nowhere for now.
  def region_page_href(href) = href.presence.then { _1 == "null" ? nil : _1 } || "#"
end
