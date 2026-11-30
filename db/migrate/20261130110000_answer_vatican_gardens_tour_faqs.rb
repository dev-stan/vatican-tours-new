# Answers for the Vatican Gardens in Depth FAQ, so the section shows on the tour page. Only blank answers are
# filled: one already written in the admin is kept. db/seeds/tours.yml carries the same text.
class AnswerVaticanGardensTourFaqs < ActiveRecord::Migration[8.1]
  class Tour < ActiveRecord::Base
    self.table_name = "tours"
  end

  class TourFaq < ActiveRecord::Base
    self.table_name = "tour_faqs"
  end

  TOUR_SLUG = "guided-vatican-gardens-skip-line-vatican-museums"

  ANSWERS = {
    "Can I visit the Vatican Gardens without a tour?" => "No. The Vatican Gardens are private property of the Holy See, so you can’t wander in on your own. Every visit is guided: either a group visit booked through the Vatican Museums, often by open-top electric bus with an audio guide, or a private walking visit like this one, with a dedicated guide and a permit the Vatican issues for each booking.",
    "Is this tour private?" => "Yes. Only your group and your guide take part, up to 6 guests. You walk at your own pace, stop where you like and ask questions along the way.",
    "How long does the tour last?" => "About 2 hours in the gardens with your guide. Afterwards you continue into the Vatican Museums on your own, with no time limit.",
    "Do we see the Sistine Chapel?" => "Yes. Your skip-the-line Vatican Museums ticket includes the Sistine Chapel. You visit it on your own after the garden walk, together with the Raphael Rooms and the galleries. The guide doesn’t come inside the Museums.",
    "Is the tour suitable for children or older visitors?" => "Yes, for anyone comfortable walking about 2 km outdoors, partly on slopes and gravel paths, at a gentle pace with stops. Children are welcome. If anyone in your group has limited mobility, contact us before booking and we’ll tell you whether the route suits them.",
    "How much does it cost?" => "The price is per group, not per person: €400 for 1 or 2 guests, rising to €480 for a group of 6. It includes the private guide, the Vatican Gardens permit, headsets and your Vatican Museums and Sistine Chapel ticket.",
    "What languages are available?" => "English, Spanish, Italian and German. Choose your language when you book."
  }.freeze

  def up
    tour = Tour.find_by(slug: TOUR_SLUG) or return say("#{TOUR_SLUG}: tour not found, skipped")
    ANSWERS.each do |question, answer|
      TourFaq.where(tour_id: tour.id, question:, answer: [ nil, "" ]).update_all(answer:, updated_at: Time.current)
    end
  end

  def down
    tour = Tour.find_by(slug: TOUR_SLUG) or return
    ANSWERS.each { |question, answer| TourFaq.where(tour_id: tour.id, question:, answer:).update_all(answer: nil) }
  end
end
