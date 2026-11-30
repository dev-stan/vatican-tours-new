# A full db:migrate may have loaded these already.
require_relative "20261130100100_add_route_faqs_and_links_to_vatican_gardens_tour" unless defined?(AddRouteFaqsAndLinksToVaticanGardensTour)
require_relative "20261130110000_answer_vatican_gardens_tour_faqs" unless defined?(AnswerVaticanGardensTourFaqs)

# The two earlier Vatican Gardens migrations looked the tour up by its seeds slug only, but production still
# serves it as /tours/vatican-gardens-in-depth, so they skipped it there. This one finds the tour by either slug
# and fills in only what's missing, so it's a no-op where the earlier ones already ran:
# the route and links when the tour has none, each FAQ question absent or unanswered, and Highlights dropped
# (the route covers the same stops). The content comes from those two migrations.
class AddRouteFaqsAndLinksToVaticanGardensTourByAnySlug < ActiveRecord::Migration[8.1]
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

  class UsefulLink < ActiveRecord::Base
    self.table_name = "useful_links"
  end

  SLUGS = %w[vatican-gardens-in-depth guided-vatican-gardens-skip-line-vatican-museums].freeze
  CONTENT = AddRouteFaqsAndLinksToVaticanGardensTour
  ANSWERS = AnswerVaticanGardensTourFaqs::ANSWERS

  def up
    tours = Tour.where(slug: SLUGS).to_a
    return say("#{SLUGS.join(", ")}: tour not found, skipped") if tours.empty?

    tours.each do |tour|
      Highlight.where(tour_id: tour.id).delete_all

      unless RouteStop.exists?(tour_id: tour.id)
        CONTENT::ROUTE.each_with_index { |(title, body), position| RouteStop.create!(tour_id: tour.id, title:, body:, position:) }
      end

      CONTENT::FAQS.each_with_index do |question, position|
        faq = TourFaq.find_or_initialize_by(tour_id: tour.id, question:)
        faq.position = position if faq.new_record?
        faq.answer = ANSWERS.fetch(question) if faq.answer.blank?
        faq.save!
      end

      unless UsefulLink.exists?(tour_id: tour.id)
        CONTENT::LINKS.each_with_index { |(label, url), position| UsefulLink.create!(tour_id: tour.id, label:, url:, position:) }
      end

      say "#{tour.slug}: route, FAQs and links in place"
    end
  end

  def down
    # Content only; leave it in place. Remove it in the admin if needed.
  end
end
