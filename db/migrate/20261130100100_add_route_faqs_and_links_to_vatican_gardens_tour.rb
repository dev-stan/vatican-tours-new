# Vatican Gardens in Depth gets the route timeline, FAQ questions and useful links from the page design.
# Its Highlights go: the route covers the same stops. FAQ answers are left blank to be filled in the admin;
# unanswered questions stay off the page. The content is frozen here; db/seeds/tours.yml carries the same.
# Left alone if the tour isn't in this database.
class AddRouteFaqsAndLinksToVaticanGardensTour < ActiveRecord::Migration[8.1]
  class Tour < ActiveRecord::Base
    self.table_name = "tours"
  end

  TOUR_SLUG = "guided-vatican-gardens-skip-line-vatican-museums"

  ROUTE = {
    "Behind the walls" => "The gardens sit inside the Leonine Walls, built in the 9th century after Saracen raiders sacked the old St Peter’s. Your guide explains how a defensive enclosure turned into a papal retreat. It’s quiet here: no crowds, no queues, just gravel paths, cypress and umbrella pines.",
    "Fountains and grottoes" => "The Fountain of the Eagle, built for Pope Paul V in the early 1600s, celebrates the aqueduct that brought fresh water to this hill. The Lourdes Grotto, added in 1902, is a full-size replica of the French shrine and still a place of prayer.",
    "The Casina of Pius IV" => "A Renaissance summer house designed by Pirro Ligorio, decorated with stucco reliefs, mosaics and a courtyard fountain. It now houses the Pontifical Academy of Sciences, so the interior is closed, but you see the façade up close.",
    "The dome from the garden" => "From the upper paths, Michelangelo’s dome rises above the trees with no square or crowds in front of it. The best photo stop of the tour.",
    "The Museums afterwards" => "The tour ends near the Vatican Museums. You continue inside on your own, with no time limit, to the Raphael Rooms, the galleries and the Sistine Chapel."
  }.freeze

  FAQS = [
    "Can I visit the Vatican Gardens without a tour?",
    "Is this tour private?",
    "How long does the tour last?",
    "Do we see the Sistine Chapel?",
    "Is the tour suitable for children or older visitors?",
    "How much does it cost?",
    "What languages are available?"
  ].freeze

  LINKS = {
    "Papal Gardens in Castel Gandolfo" => "/newsletter/gardens-fit-for-popes-and-cardinals",
    "Gardens of Tivoli" => "/tours/tivoli-and-hadrians-villa",
    "Villa Lante" => "/tours/rome-countryside-palaces-and-gardens"
  }.freeze

  def up
    tour = Tour.find_by(slug: TOUR_SLUG) or return say("#{TOUR_SLUG}: tour not found, skipped")
    now = Time.current
    rows = ->(list) { list.each_with_index.map { |attributes, position| attributes.merge(tour_id: tour.id, position:, created_at: now, updated_at: now) } }

    execute "DELETE FROM highlights WHERE tour_id = #{tour.id}"
    %w[route_stops tour_faqs useful_links].each { |table| execute "DELETE FROM #{table} WHERE tour_id = #{tour.id}" }

    insert_rows "route_stops", rows.(ROUTE.map { |title, body| { title:, body: } })
    insert_rows "tour_faqs", rows.(FAQS.map { |question| { question:, answer: nil } })
    insert_rows "useful_links", rows.(LINKS.map { |label, url| { label:, url: } })
  end

  def down
    tour = Tour.find_by(slug: TOUR_SLUG) or return
    %w[route_stops tour_faqs useful_links].each { |table| execute "DELETE FROM #{table} WHERE tour_id = #{tour.id}" }
    # The removed Highlights come back with a re-seed (db/seeds/tours.yml history), not here.
  end

  private
    def insert_rows(table, rows)
      model = Class.new(ActiveRecord::Base) { self.table_name = table }
      model.insert_all!(rows) if rows.any?
    end
end
