# Rewrites the "Visiting the Vatican" Travel Advisor guide as "How Much Time Do You Need to Visit the Vatican?": five ways
# to explore, from 2.5 to 8 hours, with six inline photos and, at the end, an "At a Glance" set of tour cards linking
# tours 101 to 105 (by tour code) in that order. The slug, the URL and the hero photo stay the same. The content is frozen
# here so later edits elsewhere can't change what this migration does. Left alone if the guide isn't in this database; a
# tour that isn't there just gets no card. Photos live in app/assets/images/travel-tips. In the body, a line {{name}}
# becomes an inline photo: the image is uploaded as an Active Storage blob and embedded as an ActionText attachment
# with its caption.
require_relative "20261126090000_add_visiting_the_vatican_travel_tip"

class RewriteVisitingTheVaticanTravelTip < ActiveRecord::Migration[8.1]
  # The models as they were when this migration was written.
  class Guide < ActiveRecord::Base
    self.table_name = "travel_tips"
    def self.polymorphic_name = "TravelTip"

    has_rich_text :body
  end

  class Promotion < ActiveRecord::Base
    self.table_name = "promoted_tours"
  end

  class Tour < ActiveRecord::Base
    self.table_name = "tours"
  end

  IMAGE_DIR = "app/assets/images/travel-tips"

  GUIDE = YAML.safe_load(<<~'YAML')
    slug: visiting-the-vatican
    title: How Much Time Do You Need to Visit the Vatican?
    excerpt: "Five ways to explore: from a 2.5-hour visit to the Vatican Museums to a full day that takes in the Gardens, the Dome and the Scavi beneath St Peter's Basilica."
    meta_title: How Much Time Do You Need to Visit the Vatican?
    meta_description: "From 2.5 hours to a full day: five ways to visit the Vatican Museums, St Peter's Basilica, the Dome, the Gardens and the Scavi, and how long to allow."
    cards:
      - code: 101
        title: Vatican Museums
        subtitle: Museums & Sistine Chapel
        hours: 2.5
      - code: 102
        title: Museums + St Peter's Basilica
        subtitle: Museums, Sistine Chapel & Basilica
        hours: 4
      - code: 103
        title: Museums + Basilica + Dome
        subtitle: Adds the climb to St Peter's Dome
        hours: 5
      - code: 104
        title: Museums + Gardens + Basilica + Dome
        subtitle: Adds the Vatican Gardens
        hours: 6.5
      - code: 105
        title: The Ultimate Full-Day Experience
        subtitle: Everything, plus the Scavi excavations
        hours: 8
        badge: Most complete
    images:
      square:
        file: visiting-the-vatican-01-st-peters-square.webp
        caption: St Peter's Square and the façade of St Peter's Basilica.
      maps:
        file: visiting-the-vatican-02-gallery-of-maps.webp
        caption: The Gallery of Maps, Vatican Museums.
      basilica:
        file: visiting-the-vatican-03-basilica-baldachin.webp
        caption: Interior of St Peter's Basilica, with Bernini's baldachin beneath the dome.
      dome:
        file: visiting-the-vatican-04-view-from-dome.webp
        caption: Panoramic view of St Peter's Square and Rome from the top of St Peter's Dome.
      gardens:
        file: visiting-the-vatican-06-vatican-gardens.webp
        caption: The Vatican Gardens, with St Peter's Dome in the background.
      scavi:
        file: visiting-the-vatican-05-scavi-necropolis.webp
        caption: The ancient Roman necropolis beneath St Peter's Basilica.
    body: |
      <div><strong>Five Ways to Explore</strong></div>
      {{square}}
      <div>Visiting the Vatican can take anything from a few hours to a full day. It all depends on how much time you have and how deeply you wish to explore its extraordinary artistic, historical and religious heritage.</div>
      <div>From the world-famous Vatican Museums and Sistine Chapel to the peaceful Vatican Gardens, the magnificent St Peter's Basilica and the archaeological excavations beneath it, there are several ways to experience the Vatican.</div>
      <div>Here are five possibilities to help you plan your visit.</div>
      <h2>1. Vatican Museums – 2.5 Hours</h2>
      <div>The Vatican Museums are home to one of the world's greatest art collections. A visit takes you through centuries of artistic and cultural history, from classical sculptures and Renaissance masterpieces to the extraordinary Gallery of Maps and Raphael Rooms.</div>
      <div>The experience culminates in the Sistine Chapel, where Michelangelo's celebrated ceiling and <em>The Last Judgment</em> remain among the greatest achievements in Western art.</div>
      <div>Allow approximately <strong>2.5 hours</strong> for a visit covering the principal highlights.</div>
      {{maps}}
      <h2>2. Vatican Museums and St Peter's Basilica – 4 Hours</h2>
      <div>Why limit your visit to the museums when one of the world's most magnificent churches is also part of the Vatican experience?</div>
      <div>After exploring the Vatican Museums and Sistine Chapel, continue to St Peter's Basilica. Discover Michelangelo's Pietà, Bernini's monumental bronze baldachin and the extraordinary architecture of this remarkable church.</div>
      <div>This combination offers an excellent introduction to the artistic and spiritual heritage of the Vatican. Allow approximately <strong>4 hours</strong> for both visits.</div>
      {{basilica}}
      <h2>3. Vatican Museums, St Peter's Basilica and the Dome – 5 Hours</h2>
      <div>For a more complete experience, add the climb to the top of St Peter's Dome.</div>
      <div>Designed by Michelangelo, the Dome dominates the Roman skyline. The ascent offers a fascinating opportunity to appreciate its architecture at close quarters, followed by spectacular panoramic views across Rome and Vatican City.</div>
      <div>It is an unforgettable way to conclude your visit. Allow approximately <strong>5 hours</strong> for the museums, basilica and Dome.</div>
      {{dome}}
      <h2>4. Vatican Museums, Vatican Gardens, St Peter's Basilica and the Dome – 6.5 Hours</h2>
      <div>Beyond the museums and basilica lies another, less familiar side of the Vatican: its beautiful gardens.</div>
      <div>Covering a substantial part of Vatican City, the Vatican Gardens offer a peaceful retreat of landscaped lawns, fountains, sculptures, historic buildings and carefully maintained greenery.</div>
      <div>A visit to the gardens adds a completely different dimension to the experience, combining art, architecture, nature and history. Continue afterwards to St Peter's Basilica and its Dome. Allow approximately <strong>6.5 hours</strong> for this more comprehensive Vatican experience.</div>
      {{gardens}}
      <h2>5. The Vatican: The Ultimate Full-Day Experience – 8 Hours</h2>
      <div>For those who want to discover the Vatican in greater depth, a full day allows time to explore places that most visitors never get to see.</div>
      <div>In addition to the Vatican Museums, Sistine Chapel, Vatican Gardens, St Peter's Basilica and the Dome, this experience includes the Scavi archaeological excavations beneath the Basilica.</div>
      <div>The Scavi visit takes you into the ancient Roman necropolis, where archaeological discoveries provide fascinating insights into the early history of Christianity and the traditional burial place of St Peter.</div>
      <div>Visiting the Tomb of St Peter is an exceptionally special experience and requires a separate advance reservation. This is the most comprehensive way to explore the Vatican, bringing together its artistic treasures, gardens, architecture and extraordinary archaeological heritage. Allow approximately <strong>8 hours</strong> for the complete experience.</div>
      {{scavi}}
      <h2>At a Glance: How Much Time Should You Allow?</h2>
      <div>Your Vatican visit, from 2.5 to 8 hours. Select a tour to see full details and book.</div>
  YAML

  def up
    guide = Guide.find_by(slug: GUIDE["slug"]) or return say("#{GUIDE["slug"]}: guide not found, skipped")

    guide.update!(**GUIDE.slice("title", "excerpt", "meta_title", "meta_description").symbolize_keys, body: body_with_images)

    Promotion.where(post_type: "TravelTip", post_id: guide.id).delete_all
    GUIDE["cards"].each_with_index do |card, i|
      tour = Tour.find_by(code: card["code"]) or next say("tour #{card["code"]}: not found, no card for \"#{card["title"]}\"")
      Promotion.create!(post_type: "TravelTip", post_id: guide.id, tour_id: tour.id, position: i + 1,
                        label: card["title"], subtitle: card["subtitle"], hours: card["hours"], badge: card["badge"])
    end
    say "#{guide.title}: rewritten"
  end

  # Back to the guide as AddVisitingTheVaticanTravelTip wrote it, without booking buttons.
  def down
    return unless (guide = Guide.find_by(slug: GUIDE["slug"]))

    Promotion.where(post_type: "TravelTip", post_id: guide.id).delete_all
    original = AddVisitingTheVaticanTravelTip::GUIDE
    guide.update!(**original.slice("title", "excerpt", "meta_title", "meta_description", "body").symbolize_keys)
  end

  private

  # Swaps each {{name}} placeholder for an ActionText attachment of the uploaded photo.
  def body_with_images
    GUIDE["body"].gsub(/\{\{(\w+)\}\}/) do
      image = GUIDE["images"].fetch(Regexp.last_match(1))
      blob = ActiveStorage::Blob.create_and_upload!(**image_upload(image["file"]))
      %(<action-text-attachment sgid="#{blob.attachable_sgid}" content-type="image/webp" ) +
        %(filename="#{ERB::Util.h(image["file"])}" caption="#{ERB::Util.h(image["caption"])}"></action-text-attachment>)
    end
  end

  def image_upload(file)
    { io: Rails.root.join(IMAGE_DIR, file).open, filename: file, content_type: "image/webp" }
  end
end
