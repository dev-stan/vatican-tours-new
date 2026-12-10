# Vatican Scavi and St. Peter's Tomb: Adult (18+) and Teenager (15–17) tickets at €95 per person, nothing else.
# The two earlier Scavi migrations looked the tour up by its new slug only, so on production, where the tour still
# has its old slug, they skipped it and the old "Group, N guests" tickets stayed. This one matches either slug.
# Bookings keep their own copy of ticket prices, so removing ticket types doesn't touch them. Safe to re-run.
class SetVaticanScaviAdultAndTeenagerTickets < ActiveRecord::Migration[8.1]
  SLUGS = %w[vatican-scavi-st-peters-tomb necropolis-st-peters-tomb-skip-line-st-peters].freeze
  PRICE_CENTS = 95_00
  TICKETS = [
    { name: "Adult", min_age: 18, max_age: nil },
    { name: "Teenager", min_age: 15, max_age: 17 }
  ].freeze

  class Tour < ActiveRecord::Base
    self.table_name = "tours"
  end

  class TicketType < ActiveRecord::Base
    self.table_name = "ticket_types"
  end

  class Departure < ActiveRecord::Base
    self.table_name = "departures"
  end

  def up
    tours = Tour.where(slug: SLUGS)
    return say("Vatican Scavi: not found, skipped") if tours.none?

    tours.each do |tour|
      # Everything but the group Adult and Teenager tickets goes, before those two are written.
      TicketType.where(tour_id: tour.id).where.not(kind: "group", name: TICKETS.map { |ticket| ticket[:name] }).delete_all

      TICKETS.each_with_index do |ticket, position|
        TicketType.find_or_initialize_by(tour_id: tour.id, kind: "group", name: ticket[:name])
                  .update!(min_age: ticket[:min_age], max_age: ticket[:max_age], max_guests: nil,
                           price_cents: PRICE_CENTS, position:)
      end

      # Only group tickets are sold now: unbooked private departures go.
      Departure.where(tour_id: tour.id).where.not(kind: "group")
               .where("NOT EXISTS (SELECT 1 FROM bookings WHERE bookings.departure_id = departures.id)")
               .delete_all

      say "#{tour.title} (#{tour.slug}): Adult and Teenager at €95"
      say "#{tour.title}: no group departures, add some in the admin", true unless Departure.exists?(tour_id: tour.id, kind: "group")
    end
  end

  def down
    raise ActiveRecord::IrreversibleMigration, "Previous Scavi ticket types aren't stored; restore from a backup"
  end
end
