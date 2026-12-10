# Fills "Further reading" on the tour pages: each travel tip, blog post and newsletter article is linked to the tours
# whose itinerary it actually talks about (the same sites, towns, wineries or day trip). Tours and posts are found by
# slug; a missing one is skipped, and a link that already exists is left alone. New links go after any the tour already
# has, in the order listed. The page shows the first six live ones.
#
# Left out on purpose, as no tour goes near them: the affordable Rome hotels round-up, Osteria Francescana (Modena)
# and Renzo Piano's Auditorium.
class AddFurtherReadingToTours < ActiveRecord::Migration[8.1]
  # The models as they were when this migration was written.
  class Tour < ActiveRecord::Base
    self.table_name = "tours"
  end

  class PlanningArticle < ActiveRecord::Base
    self.table_name = "planning_articles"
  end

  ARTICLE_TABLES = {
    "TravelTip" => "travel_tips",
    "BlogPost" => "blog_posts",
    "NewsletterArticle" => "newsletter_articles"
  }.freeze

  VISITING_THE_VATICAN = [ "TravelTip", "visiting-the-vatican" ].freeze
  MEET_THE_POPE = [ "TravelTip", "how-to-meet-the-pope-in-rome" ].freeze
  EATING_IN_ITALY = [ "TravelTip", "things-not-to-do-when-eating-in-italy" ].freeze
  POMPEII_AMALFI_FROM_ROME = [ "TravelTip", "pompeii-and-amalfi-coast-day-trip-from-rome" ].freeze
  PAPAL_AUDIENCE_TICKETS = [ "BlogPost", "papal-audience-tickets" ].freeze
  LAGOON_WINERIES = [ "NewsletterArticle", "venetian-lagoon-wineries" ].freeze
  AMALFI_TOWNS = [ "NewsletterArticle", "amalfi-coast-towns" ].freeze
  CARAVAGGIO = [ "NewsletterArticle", "caravaggio-in-rome" ].freeze
  ST_PETERS_MUSIC = [ "NewsletterArticle", "music-of-st-peters-basilica" ].freeze
  TUSCAN_VINEYARD_HOTELS = [ "NewsletterArticle", "tuscany-most-beautiful-vineyard-hotels" ].freeze
  PAPAL_GARDENS = [ "NewsletterArticle", "gardens-fit-for-popes-and-cardinals" ].freeze
  BAIA = [ "NewsletterArticle", "baia-roman-resort-you-visit-in-a-wetsuit" ].freeze
  VANNULO_MOZZARELLA = [ "NewsletterArticle", "tenuta-vannulo-best-buffalo-mozzarella" ].freeze
  EREMITO_UMBRIA = [ "NewsletterArticle", "eremito-vacation-for-the-soul-umbria" ].freeze
  PUGLIA_MASSERIE = [ "NewsletterArticle", "best-masserie-in-puglia" ].freeze

  # Tour slug => its further reading, most relevant first.
  READING = {
    # Vatican City
    "guided-tour-essential-vatican-priority-passes" => [ VISITING_THE_VATICAN, ST_PETERS_MUSIC, MEET_THE_POPE ],
    "essential-vatican-priority-passes" => [ VISITING_THE_VATICAN, ST_PETERS_MUSIC, MEET_THE_POPE ],
    "guided-in-depth-vatican-priority-passes" => [ VISITING_THE_VATICAN, ST_PETERS_MUSIC, MEET_THE_POPE ],
    "top-vatican-sites-priority-passes" => [ VISITING_THE_VATICAN, ST_PETERS_MUSIC, MEET_THE_POPE ],
    "all-vatican-priority-passes" => [ VISITING_THE_VATICAN, PAPAL_GARDENS, ST_PETERS_MUSIC, MEET_THE_POPE ],
    "necropolis-st-peters-tomb-skip-line-st-peters" => [ VISITING_THE_VATICAN, ST_PETERS_MUSIC ],
    "highlights-st-peters-basilica-dome-papal-tombs" => [ VISITING_THE_VATICAN, ST_PETERS_MUSIC, MEET_THE_POPE ],
    "guided-vatican-gardens-skip-line-vatican-museums" => [ PAPAL_GARDENS, VISITING_THE_VATICAN ],
    "audience-tickets-assistance-on-site" => [ PAPAL_AUDIENCE_TICKETS, MEET_THE_POPE, VISITING_THE_VATICAN ],

    # Rome and its day trips
    "rome-baroque-walking-tour" => [ CARAVAGGIO ],
    "tivoli-and-hadrians-villa" => [ PAPAL_GARDENS ],
    "rome-countryside-palaces-and-gardens" => [ PAPAL_GARDENS ],
    "roman-hills-and-winery" => [ PAPAL_GARDENS, EATING_IN_ITALY ],
    "pompeii-and-oplontis" => [ POMPEII_AMALFI_FROM_ROME ],
    "pompeii-herculaneum-oplontis" => [ POMPEII_AMALFI_FROM_ROME ],
    "pompeii-herculaneum-vesuvius" => [ POMPEII_AMALFI_FROM_ROME ],
    "pompeii-amalfi-coast-positano" => [ POMPEII_AMALFI_FROM_ROME, AMALFI_TOWNS, VANNULO_MOZZARELLA ],
    "pompeii-sorrento-capri" => [ POMPEII_AMALFI_FROM_ROME ],

    # Naples, Pompeii and the Amalfi Coast
    "essential-naples-part-one" => [ BAIA ],
    "essential-naples-part-two" => [ BAIA ],
    "naples-in-depth" => [ BAIA ],
    "naples-and-pompeii" => [ BAIA ],
    "naples-pompeii-herculaneum-oplontis" => [ BAIA ],
    "amalfi-coast-positano-amalfi-ravello" => [ AMALFI_TOWNS, VANNULO_MOZZARELLA ],
    "naples-pompeii-and-amalfi-coast" => [ AMALFI_TOWNS, POMPEII_AMALFI_FROM_ROME, VANNULO_MOZZARELLA ],
    "taormina-to-amalfi-coast-transfer" => [ AMALFI_TOWNS ],

    # Venice lagoon
    "venice-lagoon-and-winery" => [ LAGOON_WINERIES ],
    "venice-lagoon-murano-burano-torcello" => [ LAGOON_WINERIES ],
    "murano-and-burano-water-taxi" => [ LAGOON_WINERIES ],

    # Tuscan countryside and wine
    "tuscany-villages-and-countryside" => [ TUSCAN_VINEYARD_HOTELS ],
    "florence-chianti-siena" => [ TUSCAN_VINEYARD_HOTELS ],
    "tuscan-classic-towns-villages-countryside" => [ TUSCAN_VINEYARD_HOTELS ],
    "tuscan-classic-winery-tour-and-tasting" => [ TUSCAN_VINEYARD_HOTELS ],
    "serious-wine-maker-brunello-and-chianti" => [ TUSCAN_VINEYARD_HOTELS ],
    "short-chianti-day-lunch-and-winery" => [ TUSCAN_VINEYARD_HOTELS ],

    # Umbria (not the family day in Orvieto: Eremito is adults only)
    "assisi-and-umbria" => [ EREMITO_UMBRIA ],
    "assisi-and-cortona-day-in-umbria" => [ EREMITO_UMBRIA ],
    "orvieto-and-civita-di-bagnoregio" => [ EREMITO_UMBRIA ],
    "assisi-by-train-from-rome" => [ EREMITO_UMBRIA ],
    "orvieto-and-winery-visit" => [ EREMITO_UMBRIA ],
    "umbria-for-serious-wine-lovers" => [ EREMITO_UMBRIA ],
    "assisi-and-perugia-transfer-rome-florence" => [ EREMITO_UMBRIA ],

    # Puglia: the Valle d'Itria and Adriatic coast, where the masserie are
    "matera-and-alberobello-from-bari" => [ PUGLIA_MASSERIE ],
    "alberobello-and-valle-d-itria-from-bari" => [ PUGLIA_MASSERIE ],
    "polignano-a-mare-and-monopoli-from-bari" => [ PUGLIA_MASSERIE ],
    "puglia-for-serious-wine-lovers" => [ PUGLIA_MASSERIE ],

    # Food tours
    "palermo-food-tour" => [ EATING_IN_ITALY ],
    "bari-taste-of-authentic-southern-italy" => [ EATING_IN_ITALY ],
    "lecce-baroque-walk-and-pasticciotto-tasting" => [ EATING_IN_ITALY ]
  }.freeze

  def up
    each_link do |tour, article_type, article_id|
      scope = PlanningArticle.where(tour_id: tour.id)
      next if scope.exists?(article_type: article_type, article_id: article_id)

      position = (scope.maximum(:position) || -1) + 1
      PlanningArticle.create!(tour_id: tour.id, article_type: article_type, article_id: article_id, position: position)
    end
  end

  def down
    each_link do |tour, article_type, article_id|
      PlanningArticle.where(tour_id: tour.id, article_type: article_type, article_id: article_id).delete_all
    end
  end

  private

  def each_link
    READING.each do |tour_slug, articles|
      tour = Tour.find_by(slug: tour_slug) or next

      articles.each do |article_type, article_slug|
        article_id = select_value("SELECT id FROM #{ARTICLE_TABLES.fetch(article_type)} WHERE slug = #{quote(article_slug)}")
        yield tour, article_type, article_id if article_id
      end
    end
  end
end
