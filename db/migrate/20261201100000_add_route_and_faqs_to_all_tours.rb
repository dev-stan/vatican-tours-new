require "yaml"
# A full db:migrate may have loaded it already.
require_relative "20261130100100_add_route_faqs_and_links_to_vatican_gardens_tour" unless defined?(AddRouteFaqsAndLinksToVaticanGardensTour)

# Gives every tour a "What you’ll see on the route" timeline and a FAQ, and drops its Highlights once it has a
# route (the route covers the same ground).
#
# The content is frozen in the YAML files beside this migration, one per region
# (db/migrate/20261201100000_add_route_and_faqs_to_all_tours/*.yml). Each entry lists every slug the tour is known
# by, since production still serves some tours under their old slugs (e.g. vatican-city-essentials). Only
# `.rb` files in db/migrate are migrations, so Rails ignores the YAML.
#
# Four FAQs are written from each tour's own records rather than the YAML, so they are right in every database:
# private or group ("Is this tour private?"), how pricing works, the languages, and the cancellation policy.
# An entry that answers one of those questions itself overrides the generated answer.
#
# Safe to re-run and to run over hand edits: a tour that already has route stops keeps them, a FAQ question
# already present keeps its answer unless it is blank, and new questions go after existing ones.
# db/seeds/tours.yml does not carry this content, so re-seeding a tour replaces its route and FAQ.
class AddRouteAndFaqsToAllTours < ActiveRecord::Migration[8.1]
  class Tour < ActiveRecord::Base
    self.table_name = "tours"
  end

  class Highlight < ActiveRecord::Base
    self.table_name = "highlights"
  end

  class RouteStop < ActiveRecord::Base
    self.table_name = "route_stops"
  end

  class TourFaq < ActiveRecord::Base
    self.table_name = "tour_faqs"
  end

  class TicketType < ActiveRecord::Base
    self.table_name = "ticket_types"
  end

  class Departure < ActiveRecord::Base
    self.table_name = "departures"
  end

  class TourFact < ActiveRecord::Base
    self.table_name = "tour_facts"
  end

  CONTENT_DIR = File.expand_path("20261201100000_add_route_and_faqs_to_all_tours", __dir__)

  LANGUAGE_NAMES = { "en" => "English", "es" => "Spanish", "fr" => "French", "it" => "Italian", "de" => "German",
                     "pt" => "Portuguese" }.freeze

  PRIVATE_QUESTION = "Is this tour private?"
  PRICE_QUESTION = "How much does it cost?"
  LANGUAGE_QUESTION = "What languages are available?"
  CANCELLATION_QUESTION = "What is the cancellation policy?"

  # The Vatican Gardens tour's FAQ questions belong to earlier migrations; down leaves them alone.
  GARDENS_SLUGS = %w[guided-vatican-gardens-skip-line-vatican-museums vatican-gardens-in-depth].freeze
  EARLIER_FAQS = AddRouteFaqsAndLinksToVaticanGardensTour::FAQS

  def up
    covered = []
    self.class.entries.each do |entry|
      tours = Tour.where(slug: entry.fetch("slugs")).to_a
      next say("#{entry["slugs"].join(" / ")}: not in this database, skipped") if tours.empty?

      tours.each do |tour|
        add_route(tour, entry.fetch("route", {}))
        add_faqs(tour, faqs_for(tour, entry))
        Highlight.where(tour_id: tour.id).delete_all if RouteStop.exists?(tour_id: tour.id)
        covered << tour.id
        say "#{tour.slug}: route and FAQ in place"
      end
    end

    Tour.where.not(id: covered).pluck(:slug).each { |slug| say "#{slug}: no content in this migration, left as is" }
  end

  def down
    # Removes only what this migration wrote and nobody has edited since, leaving the Vatican Gardens FAQ the
    # earlier migrations wrote (its languages answer matches the generated one word for word). Deleted
    # Highlights come back with a re-seed (db/seeds/tours.yml), not here.
    self.class.entries.each do |entry|
      Tour.where(slug: entry.fetch("slugs")).find_each do |tour|
        entry.fetch("route", {}).each { |title, body| RouteStop.where(tour_id: tour.id, title:, body:).delete_all }
        earlier = GARDENS_SLUGS.include?(tour.slug) ? EARLIER_FAQS : []
        faqs_for(tour, entry).except(*earlier).each do |question, answer|
          TourFaq.where(tour_id: tour.id, question:, answer:).delete_all
        end
      end
    end
  end

  # All entries, checked: every entry has slugs, and no slug belongs to two entries.
  def self.entries
    @entries ||= Dir[File.join(CONTENT_DIR, "*.yml")].sort.flat_map { |file| YAML.load_file(file) }.tap do |entries|
      slugs = entries.flat_map { |entry| Array(entry.fetch("slugs")) }
      duplicates = slugs.tally.select { |_, count| count > 1 }.keys
      raise "Slugs listed twice in #{CONTENT_DIR}: #{duplicates.join(", ")}" if duplicates.any?
    end
  end

  private
    def add_route(tour, route)
      return if route.empty? || RouteStop.exists?(tour_id: tour.id)

      route.each_with_index { |(title, body), position| RouteStop.create!(tour_id: tour.id, title:, body:, position:) }
    end

    def add_faqs(tour, faqs)
      position = (TourFaq.where(tour_id: tour.id).maximum(:position) || -1) + 1
      faqs.each do |question, answer|
        faq = TourFaq.find_or_initialize_by(tour_id: tour.id, question:)
        if faq.new_record?
          faq.position = position
          position += 1
        end
        faq.answer = answer if faq.answer.blank?
        faq.save!
      end
    end

    # The private/group question first, then the entry's own questions, then price, languages and cancellation.
    def faqs_for(tour, entry)
      written = entry.fetch("faqs", {})
      generated = {
        PRIVATE_QUESTION => (private_answer(tour) unless self_guided?(tour) || entry["no_private_question"]),
        PRICE_QUESTION => price_answer(tour),
        LANGUAGE_QUESTION => language_answer(tour),
        CANCELLATION_QUESTION => cancellation_answer(tour)
      }.compact

      head = generated.slice(PRIVATE_QUESTION).merge(written.slice(PRIVATE_QUESTION))
      tail = generated.except(PRIVATE_QUESTION).merge(written.slice(*generated.keys))
      head.merge(written.except(*generated.keys)).merge(tail).compact_blank
    end

    def self_guided?(tour)
      Array(tour.tags).include?("self_guided")
    end

    def tickets(tour)
      @tickets ||= {}
      @tickets[tour.id] ||= TicketType.where(tour_id: tour.id).order(:position).to_a
    end

    def private_tickets(tour) = tickets(tour).select { |ticket| ticket.kind == "private" }
    def group_tickets(tour) = tickets(tour).select { |ticket| ticket.kind == "group" }

    def private_limit(tour)
      limits = private_tickets(tour).map(&:max_guests)
      limits.include?(nil) ? nil : limits.max
    end

    def group_capacity(tour)
      Departure.where(tour_id: tour.id, kind: "group").order(starts_at: :desc).pick(:capacity)
    end

    def private_answer(tour)
      limit = private_limit(tour)
      party = limit ? "your party only, up to #{limit} #{"guest".pluralize(limit)}" : "your party only"
      capacity = group_capacity(tour)
      group = capacity ? "a small group of no more than #{capacity} guests" : "a small group"

      if private_tickets(tour).any? && group_tickets(tour).any?
        "It’s up to you. Join #{group}, or book it privately for #{party}. A private tour runs at your pace, and " \
          "the route bends to your questions."
      elsif private_tickets(tour).any?
        "Yes. It’s just you and your own guide#{" (up to #{limit} #{"guest".pluralize(limit)})" if limit}. " \
          "You set the pace, stop where you like and ask questions along the way."
      elsif group_tickets(tour).any?
        "No. It runs as #{group}, so everyone gets to hear, ask and see. Contact us if you’d like a private date."
      end
    end

    def price_answer(tour)
      group = group_tickets(tour)
      private = private_tickets(tour)
      return if group.empty? && private.empty?

      parts = []
      if group.any?
        names = group.map(&:name)
        child = group.find { |ticket| ticket.name == "Child" }
        infant = group.find { |ticket| ticket.name == "Infant" }
        text = "Group tickets are priced per person"
        text += ": adults pay the full price" if names.include?("Adult")
        text += ", children #{ages(child)} pay less" if child
        text += ", and children #{ages(infant)} go free" if infant && infant.price_cents.zero?
        parts << "#{text}."
      end
      if private.any?
        booking = Array(tour.tags).include?("transfers") ? "A private transfer" : "A private tour"
        parts << if private.size > 1
          "#{booking} is priced for the whole party, not per person, and the price steps up with the size of " \
            "your group#{" (up to #{private_limit(tour)} guests)" if private_limit(tour)}."
        else
          "#{booking} is one price for the whole party#{" of up to #{private_limit(tour)} guests" if private_limit(tour)}, not per person."
        end
      end
      parts << "Pick a date and the number of guests and the booking box shows your total before you pay. " \
               "Everything listed under “What’s included” is in the price."
      parts.join(" ")
    end

    def ages(ticket)
      return "under #{ticket.max_age + 1}" if ticket.min_age.to_i.zero? && ticket.max_age

      ticket.max_age ? "aged #{ticket.min_age}–#{ticket.max_age}" : "#{ticket.min_age} and over"
    end

    def language_answer(tour)
      names = Array(tour.languages).filter_map { |code| LANGUAGE_NAMES[code] }
      return if names.empty?
      return "#{names.first}." if names.one?

      "#{names[0..-2].join(", ")} and #{names.last}. Choose your language when you book."
    end

    def cancellation_answer(tour)
      policy = TourFact.where(tour_id: tour.id, label: "Cancellation").pick(:body)
      return if policy.blank?

      "#{policy.squish} To cancel or move your booking to another date, contact us as early as you can."
    end
end
