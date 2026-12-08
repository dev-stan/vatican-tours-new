# This file should ensure the existence of records required to run the application in every environment (production,
# development, test). The code here should be idempotent so that it can be executed at any point in every environment.
# The data can then be loaded with the bin/rails db:seed command (or created alongside the database with db:setup).

require_relative "migrate/20261208100300_add_placeholder_reviews_to_tours" unless defined?(AddPlaceholderReviewsToTours)

CANCELLATION = "Cancellations made less than 7 days before the tour are non-refundable.\nPre-booked admission tickets are non-refundable, regardless of the cancellation date."
CLOSED_DAYS = ->(from, to) { (from.year..to.year).flat_map { |year| [ Date.new(year, 12, 25), Date.new(year, 1, 1) ] } }

# Photos are replaced only when the list in tours.yml changes, so re-seeding doesn't re-upload them.
def attach_photos(tour, files)
  return if tour.photos.map { |photo| photo.filename.to_s } == files

  tour.photos.purge
  files.each do |file|
    path = Rails.root.join("app/assets/images/tours", file)
    tour.photos.attach(io: path.open, filename: file, content_type: "image/webp")
  end
end

# Slugs of tours since renamed or dropped from tours.yml. They go before seeding so their codes are free
# for the new tours; one with bookings can't be deleted, so it's unpublished and loses its code instead.
RETIRED_SLUGS = %w[
  self-guided-vatican-museums-sistine-chapel self-guided-all-vatican-priority-passes vatican-city-essentials
  st-peters-in-depth vatican-gardens-in-depth vatican-scavi-st-peters-tomb essential-vatican-museums
  vatican-city-in-depth self-guided-all-day-in-vatican-city all-day-in-vatican-city papal-audience-tickets-assistance
].freeze

Tour.where(slug: RETIRED_SLUGS).find_each do |tour|
  if tour.bookings.exists?
    tour.update!(code: nil, status: "draft")
    puts "#{tour.title}: has bookings, unpublished instead of deleted"
  else
    tour.departures.delete_all(:delete_all)
    tour.destroy!
    puts "#{tour.title}: deleted"
  end
end

from = Date.current
to = from + 8.weeks

YAML.load_file(Rails.root.join("db/seeds/tours.yml")).each do |data|
  tour = Tour.find_or_initialize_by(slug: data["slug"])
  tour.update!(
    **data.slice("title", "tagline", "subtitle", "region", "transport", "meeting_point", "languages", "tags",
               "what_customers_think", "customer_name", "customer_origin").symbolize_keys,
    code: data["code"],
    badge: data["badge"],
    what_we_think: data["what_we_think"].strip,
    finer_details: data["finer_details"].strip,
    duration_minutes: (data["hours"] * 60).to_i,
    status: "published"
  )

  # Content blocks are replaced wholesale so re-running the seeds never duplicates them.
  tour.highlights.delete_all
  data.fetch("highlights", {}).each_with_index { |(title, body), position| tour.highlights.create!(title:, body:, position:) }

  tour.route_stops.delete_all
  data.fetch("route", {}).each_with_index { |(title, body), position| tour.route_stops.create!(title:, body:, position:) }

  # FAQ answers filled in the admin survive a re-seed while the question is unchanged.
  answers = tour.tour_faqs.pluck(:question, :answer).to_h
  tour.tour_faqs.delete_all
  data.fetch("faqs", {}).each_with_index do |(question, answer), position|
    tour.tour_faqs.create!(question:, answer: answer.presence || answers[question], position:)
  end

  tour.useful_links.delete_all
  data.fetch("links", {}).each_with_index { |(label, url), position| tour.useful_links.create!(label:, url:, position:) }

  tour.inclusions.delete_all
  inclusions = data["included"].map { |label| [ label, true ] } + data["excluded"].map { |label| [ label, false ] }
  inclusions.each_with_index { |(label, included), position| tour.inclusions.create!(label:, included:, position:) }

  tour.tour_facts.delete_all
  data["facts"].merge("Cancellation" => CANCELLATION)
               .each_with_index { |(label, body), position| tour.tour_facts.create!(label:, body:, position:) }

  # Ticket types are updated in place: bookings snapshot their prices, but keep ids stable anyway.
  prices = data["prices"]
  tickets = []
  if prices["adult"]
    tickets << { kind: "group", name: "Adult", min_age: 18, max_age: nil, max_guests: nil, price_cents: prices["adult"] * 100 }
    if prices["teen"] # For tours that admit no one under 15, e.g. the Scavi.
      tickets << { kind: "group", name: "Teenager", min_age: 15, max_age: 17, max_guests: nil, price_cents: prices["teen"] * 100 }
    end
    if prices["child"] # Without a child price there are no Child/Infant tickets.
      tickets << { kind: "group", name: "Child", min_age: 6, max_age: 17, max_guests: nil, price_cents: prices["child"] * 100 }
      tickets << { kind: "group", name: "Infant", min_age: 0, max_age: 5, max_guests: nil, price_cents: 0 }
    end
  end
  case prices["private"]
  when Array # One private ticket per party size.
    prices["private"].each.with_index(1) do |price, guests|
      tickets << { kind: "private", name: "Private, #{guests} #{"guest".pluralize(guests)}", min_age: nil, max_age: nil, max_guests: guests, price_cents: price * 100 }
    end
  when Integer
    tickets << { kind: "private", name: "Private group", min_age: nil, max_age: nil, max_guests: prices["max_guests"], price_cents: prices["private"] * 100 }
  end

  kept = tickets.each_with_index.map do |attributes, position|
    ticket = tour.ticket_types.find_or_initialize_by(kind: attributes[:kind], name: attributes[:name])
    ticket.update!(attributes.merge(position: position))
    ticket.id
  end
  # Bookings keep their own copy of ticket prices, so dropped ticket types can go.
  tour.ticket_types.where.not(id: kept).delete_all

  attach_photos(tour, data.fetch("photos", []))

  # Lorem ipsum reviews until real ones are entered in the admin; a tour's own reviews are never touched.
  if tour.reviews.none?
    AddPlaceholderReviewsToTours::REVIEWS.each_with_index do |(author_name, author_origin, rating, body), position|
      tour.reviews.create!(author_name:, author_origin:, rating:, body:, position:,
                           reviewed_on: Date.new(2026, 10 - position, 1), source: "Own bookings")
    end
  end

  # Departures only for the kinds the tour sells; unbooked ones of a kind it no longer sells go.
  kinds = tickets.map { |ticket| ticket[:kind] }.uniq
  tour.departures.where.not(kind: kinds).where.missing(:bookings).delete_all

  days = data.fetch("days", Departures::Generator::DAYS).map(&:to_sym)
  created = { "group" => data.fetch("capacity", 12), "private" => 1 }.slice(*kinds).sum do |kind, capacity|
    Departures::Generator.call(tour:, kind:, times: data["times"], days:, capacity:, from:, to:,
                               skip_dates: CLOSED_DAYS.(from, to))
  end
  puts "#{tour.title}: #{created} departures created"
end

# Newsletter articles. Images are replaced only when the file name in articles.yml changes.
YAML.load_file(Rails.root.join("db/seeds/newsletter_articles.yml")).each do |data|
  article = NewsletterArticle.find_or_initialize_by(slug: data["slug"])
  article.update!(
    **data.slice("title", "excerpt", "body").symbolize_keys,
    published_at: Time.zone.parse(data["published_at"].to_s),
    tour: data["tour"] && Tour.find_by!(slug: data["tour"]),
    status: "published"
  )

  %w[hero_image promo_image].each do |name|
    attachment = article.public_send(name)
    next if attachment.attached? && attachment.filename.to_s == data[name]

    path = Rails.root.join("app/assets/images/tours", data[name])
    attachment.attach(io: path.open, filename: data[name], content_type: "image/webp")
  end
  puts "#{article.title}: article seeded"
end
