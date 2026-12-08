# Vatican Scavi and St. Peter's Tomb (code 106): adds a Teenager ticket, ages 15–17, at the adult price of €95.
# The Excavations Office admits no one under 15. Group bookings still need at least one Adult.
class AddTeenagerTicketToVaticanScavi < ActiveRecord::Migration[8.1]
  SLUG = "necropolis-st-peters-tomb-skip-line-st-peters"

  class Tour < ActiveRecord::Base
    self.table_name = "tours"
  end

  class TicketType < ActiveRecord::Base
    self.table_name = "ticket_types"
  end

  def up
    tour = Tour.find_by(slug: SLUG)
    return say("#{SLUG}: not found, skipped") unless tour

    teen = TicketType.find_or_initialize_by(tour_id: tour.id, kind: "group", name: "Teenager")
    teen.update!(min_age: 15, max_age: 17, max_guests: nil, price_cents: 95_00, position: 1)
    say "#{tour.title}: Teenager ticket at €95"
  end

  def down
    tour = Tour.find_by(slug: SLUG)
    TicketType.where(tour_id: tour.id, kind: "group", name: "Teenager").delete_all if tour
  end
end
