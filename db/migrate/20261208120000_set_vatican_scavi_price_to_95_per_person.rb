# Vatican Scavi and St. Peter's Tomb (code 106) sells one ticket only: €95 per person.
# The Adult ticket goes to €95 and every other ticket type (Child, Infant, any private) is removed.
# Bookings keep their own copy of ticket prices, so removing ticket types doesn't touch them.
class SetVaticanScaviPriceTo95PerPerson < ActiveRecord::Migration[8.1]
  SLUG = "necropolis-st-peters-tomb-skip-line-st-peters"
  PRICE_CENTS = 95_00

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
    tour = Tour.find_by(slug: SLUG)
    return say("#{SLUG}: not found, skipped") unless tour

    adult = TicketType.find_or_initialize_by(tour_id: tour.id, kind: "group", name: "Adult")
    adult.update!(min_age: 18, max_age: nil, max_guests: nil, price_cents: PRICE_CENTS, position: 0)
    TicketType.where(tour_id: tour.id).where.not(id: adult.id).delete_all

    # Only group tickets are sold now: unbooked private departures go.
    Departure.where(tour_id: tour.id).where.not(kind: "group")
             .where("NOT EXISTS (SELECT 1 FROM bookings WHERE bookings.departure_id = departures.id)")
             .delete_all

    say "#{tour.title}: €95 per person"
  end

  def down
    raise ActiveRecord::IrreversibleMigration, "Previous Scavi ticket types aren't stored; restore from a backup"
  end
end
