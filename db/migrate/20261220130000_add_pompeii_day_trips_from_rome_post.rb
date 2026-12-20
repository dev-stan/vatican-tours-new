# Adds "Pompeii day trips from Rome by train: our tours and how to extend your day" (/blog/pompeii-day-trip-from-rome-by-train),
# filed under Rome: how our private Pompeii day trips work (high-speed train, private driver in Naples, local guide), a
# typical day, what to see in Pompeii, the five tours that extend the day, a comparison table, practical tips and a call
# to action. It also links the post from the five Pompeii-from-Rome tour pages ("Further reading") and adds a related
# reading line to the end of the papal gardens post.
#
# SEO notes applied: meta title and description, the H1 holding the focus keyword, an id on every h2, alt text and file
# names from the brief, the comparison table as a real <table> with <th scope="col"> in a scrolling wrapper, internal
# links to /day-trips-from-rome, each tour page (tour name as the anchor) and /plan-your-trip/. Image rights still to
# settle before go-live: the paved street photo carries a "Magical Italy" watermark, the courtyard photo shows
# "© Claire Munn", and the lunch photo's location is unverified (swap in one from the real lunch stop). The Villa of the
# Mysteries photo is small (693 px wide): replace it when we have a larger one.
#
# The content is frozen here so later edits elsewhere can't change what this migration does. If the blog post already
# exists it is left alone. Photos live in app/assets/images/blog; in the body, {{name}} becomes an inline photo, uploaded
# as an Active Storage blob (its alt text in the blob's metadata) and embedded as an ActionText attachment with its
# caption, and {{a+b}} becomes a gallery of those photos side by side.
class AddPompeiiDayTripsFromRomePost < ActiveRecord::Migration[8.1]
  # Each save commits straight away, so the touches its after-commit callbacks make land before the timestamps below
  # are set, not after them.
  disable_ddl_transaction!

  # The models as they were when this migration was written.
  class Post < ActiveRecord::Base
    self.table_name = "blog_posts"
    def self.polymorphic_name = "BlogPost"

    has_rich_text :body
    has_one_attached :hero_image
  end

  class Tour < ActiveRecord::Base
    self.table_name = "tours"
  end

  class PlanningArticle < ActiveRecord::Base
    self.table_name = "planning_articles"
  end

  IMAGE_DIR = "app/assets/images/blog"
  TOUR_SLUGS = %w[pompeii-and-oplontis pompeii-herculaneum-oplontis pompeii-herculaneum-vesuvius
                  pompeii-amalfi-coast-positano pompeii-sorrento-capri].freeze
  GARDENS_SLUG = "papal-gardens-day-trips-from-rome"

  POST = YAML.safe_load(<<~'YAML')
    slug: pompeii-day-trip-from-rome-by-train
    title: "Pompeii day trips from Rome by train: our tours and how to extend your day"
    published_at: 2026-12-17 00:00
    excerpt: "See Pompeii in a day from Rome: the high-speed train to Naples, a private driver and a local guide. Add Oplontis, Herculaneum, Vesuvius, the Amalfi Coast or Capri."
    meta_title: "Pompeii Day Trip from Rome by Train | Private Tours"
    meta_description: "Visit Pompeii from Rome in a day: high-speed train, a private driver in Naples and a local guide. Add Herculaneum, Vesuvius, the Amalfi Coast or Capri."
    region: Rome
    topics: Day trips, Pompeii
    hero_image:
      file: pompeii-street-mount-vesuvius.webp
      alt: Ancient street in Pompeii lined with columns, with Mount Vesuvius in the distance
      caption: Pompeii's streets, with Vesuvius on the horizon.
    images:
      train:
        file: frecciarossa-high-speed-train.webp
        alt: Red Frecciarossa high-speed train at a station platform
        caption: Rome to Naples in about 70 minutes on the high-speed train.
      street:
        file: pompeii-ancient-paved-street.webp
        alt: Ancient paved street in Pompeii lined with ruined buildings
      lunch:
        file: lunch-terrace-sea-view.webp
        alt: Lunch table with pasta and wine on a waterfront terrace
      painting:
        file: pompeii-roman-wall-painting.webp
        alt: Roman wall painting in red, black and gold with figures and painted columns
        caption: Pompeii's wall paintings still glow with colour after 2,000 years.
      courtyard:
        file: pompeii-house-courtyard-peristyle.webp
        alt: Colonnaded courtyard with red and white columns and painted walls inside a Roman house in Pompeii
        caption: "Inside a Pompeii house: a colonnaded courtyard framed by painted walls."
      mysteries:
        file: pompeii-villa-of-the-mysteries-frescoes.webp
        alt: Red frescoes of the Villa of the Mysteries in Pompeii
        caption: "The Villa of the Mysteries: the stories behind frescoes like these are what a local guide brings to life."
      oplontis:
        file: oplontis-villa-poppaea-frescoed-room.webp
        alt: Frescoed room opening onto a colonnaded garden in a Roman villa
        caption: "Oplontis: one of the best-preserved Roman villas, and rarely crowded."
      herculaneum:
        file: herculaneum-excavated-street.webp
        alt: Excavated street in Herculaneum with the modern town of Ercolano built above it
        caption: Herculaneum lay under up to 20 metres of volcanic material.
      vesuvius:
        file: mount-vesuvius-crater-path.webp
        alt: The cone of Mount Vesuvius with the summit path and the Bay of Naples in the distance
        caption: Mount Vesuvius, the volcano that buried Pompeii and Herculaneum.
      positano:
        file: positano-amalfi-coast.webp
        alt: Colourful houses of Positano on the cliffs above the sea on the Amalfi Coast
        caption: Positano, the final stop on our Pompeii and Amalfi Coast day trip.
      capri:
        file: capri-faraglioni-rocks.webp
        alt: The Faraglioni sea stacks off the coast of Capri, with boats in the bay
        caption: Capri's Faraglioni, at the end of our longest day trip.
    cta_heading: Let us take you to Pompeii
    cta_text: Want to see Pompeii with someone who knows its stories? Take the fast train from Rome, and your private driver will be waiting in Naples. A local archaeologist will walk you through the ruins. Add Herculaneum, Vesuvius, the Amalfi Coast or Capri, and we'll plan the day around you.
    cta_links:
      Check our Pompeii day trips from Rome →: /day-trips-from-rome
      Help plan my trip →: /plan-your-trip/
    newsletter_heading: Stay Close to Italy
    newsletter_text: "Once a month, our guides share what they're seeing: hidden corners, quieter times to visit and stories you won't find in guidebooks."
    footnote: Opening days, tour details and site access in Pompeii and around the Bay of Naples change through the year. Check with us for the latest details when you plan your trip.
    body: |
      <div>Yes, you can see Pompeii in a single day from Rome, and our tours make it easy. You take the high-speed train from Roma Termini to Naples in about 70 minutes. A private driver meets you at the station, and a local guide walks you through the streets of a 2,000-year-old Roman city. You're back in Rome in time for dinner.</div>
      <div>Pompeii is the headline, but it doesn't have to be the whole day. The same corner of southern Italy holds Herculaneum, a smaller and better-preserved sister city. It also has Oplontis, a lavish villa often linked to Emperor Nero's wife Poppaea, and Mount Vesuvius, the volcano that buried them all in AD 79. A little further out are the cliffs of the Amalfi Coast, the lemon groves of Sorrento and the island of Capri.</div>
      {{train}}
      <div>This post explains how our Pompeii day trips work and what a typical day looks like. It also covers what you'll see in Pompeii and the five ways you can extend your day with us.</div>
      <h2 id="how-it-works">How our Pompeii day trips work</h2>
      <div>All of our <a href="/day-trips-from-rome">Pompeii day trips from Rome</a> are private tours, just for your party, and all follow the same three-part formula:</div>
      <ol>
        <li><strong>High-speed train from Roma Termini.</strong> You reach Naples in about 70 minutes, with no motorway traffic and no 3-hour coach ride.</li>
        <li><strong>A private driver in Naples.</strong> Your driver meets you at the station and takes you from site to site. There are no local trains, no waiting for buses and no missed connections.</li>
        <li><strong>Local guides at Pompeii.</strong> An archaeologist from the area walks you through the ruins. They know the site and its stories first-hand.</li>
      </ol>
      <div>The train is the fastest and most relaxing way to cover the 230 km from Rome to Naples. The driver turns the Bay of Naples into one easy loop, so a day that would be stressful on public transport fits comfortably into 10–12 hours.</div>
      <h2 id="a-typical-day">A typical day on our tours</h2>
      <div>Every tour follows the same rhythm. Exact times depend on the train you choose when you book.</div>
      <ol>
        <li><strong>Morning, Roma Termini:</strong> make your own way to the station and board your high-speed train. There's no one to meet at Termini. Or add our optional hotel pickup, and a driver will bring you from your hotel to the station.</li>
        <li><strong>On the train:</strong> relax on the high-speed train to Naples for about 70 minutes.</li>
        <li><strong>Naples:</strong> your private driver meets you at the station and drives you to Pompeii.</li>
        <li><strong>Pompeii:</strong> explore the ancient city with your local archaeologist guide.</li>
        <li><strong>Lunch</strong>, then the afternoon: your extension. That could be Oplontis, Herculaneum, Mount Vesuvius, the Amalfi Coast or Sorrento and Capri.</li>
        <li><strong>Evening:</strong> your driver takes you back to Naples for the high-speed train to Rome.</li>
      </ol>
      <div>Most tours take about 10 hours from Roma Termini and back. The Sorrento and Capri tour takes about 12.</div>
      {{street+lunch}}
      <div class="gallery-caption">Ancient streets in the morning, lunch with a view.</div>
      <h2 id="what-to-see-in-pompeii">What you'll see in Pompeii</h2>
      <div>Pompeii covers about 66 hectares, far more than anyone can see in a day. Your guide plans a route through the highlights, which can include:</div>
      <ul>
        <li><strong>The Forum.</strong> The civic heart of the city, framed by Vesuvius.</li>
        <li><strong>The Stabian Baths.</strong> Changing rooms, hot and cold rooms, and original stucco ceilings.</li>
        <li><strong>The Lupanar.</strong> The city's best-known brothel, with frescoes that leave little to the imagination.</li>
        <li><strong>The House of the Faun.</strong> One of the grandest homes in the Roman world, where the Alexander Mosaic was found.</li>
        <li><strong>The House of the Vettii.</strong> Reopened after years of restoration, with some of Pompeii's finest wall paintings.</li>
        <li><strong>The plaster casts.</strong> Casts of victims of the eruption. They are moving and sobering.</li>
        <li><strong>The Amphitheatre.</strong> The oldest surviving Roman amphitheatre, at the far eastern end.</li>
        <li><strong>The Villa of the Mysteries.</strong> Just outside the walls, with a famous cycle of red frescoes.</li>
      </ul>
      {{painting}}
      <h3 id="why-a-local-guide">Why a local guide makes the difference</h3>
      <div>Pompeii's ruins don't explain themselves. Without context, much of it looks like roofless brick walls. Our local archaeologist guides bring the streets back to life. They show you how people shopped, bathed, worshipped and entertained themselves, and what happened in the hours after Vesuvius erupted in AD 79. They also know the site's paths, so you see the most in the time you have.</div>
      {{courtyard}}
      {{mysteries}}
      <h2 id="five-ways-to-extend-your-day">Five ways to extend your Pompeii day</h2>
      <div>Once you're in the Bay of Naples, Pompeii is one of many highlights within an hour or so. Because your driver handles every connection, you can add a second or third stop to your day. Here is what each of our five tours adds and what it includes.</div>
      <h3 id="pompeii-and-oplontis">1. Pompeii + Oplontis: the villa most visitors miss</h3>
      {{oplontis}}
      <div><strong>What it adds:</strong> Oplontis (Villa Poppaea) is a huge luxury villa a few kilometres from Pompeii, buried by the same eruption. It is often linked to Poppaea Sabina, the second wife of Emperor Nero. Its frescoes are among the best-preserved in the region, and because few tourists find it, you may have whole rooms to yourself.</div>
      <div><strong>Our tour:</strong> On our <a href="/tours/pompeii-and-oplontis">Pompeii and Oplontis</a> day trip, your driver meets you off the train in Naples. You tour Pompeii with a local guide, then drive the short hop to Oplontis. The day takes about 10 hours from Rome and back, as a private tour for just your party.</div>
      <div><strong>Best for:</strong> Art lovers and anyone who wants to see how wealthy Romans lived, away from the crowds.</div>
      <h3 id="pompeii-herculaneum-oplontis">2. Pompeii + Herculaneum + Oplontis: the archaeology triple</h3>
      {{herculaneum}}
      <div><strong>What it adds:</strong> Herculaneum was a smaller, wealthier town on the other side of Vesuvius. It was buried by deep volcanic mud rather than ash, which preserved upper floors, wooden beams and even furniture. Many visitors find it more vivid than Pompeii, and it takes only 2–3 hours to see well.</div>
      <div><strong>Our tour:</strong> On our <a href="/tours/pompeii-herculaneum-oplontis">Pompeii, Herculaneum and Oplontis</a> day trip, your driver takes you between all three sites, so the day is spent seeing ruins rather than waiting on platforms. Local guides lead the visits. The day takes about 10 hours, as a private tour for just your party.</div>
      <div><strong>Best for:</strong> History enthusiasts who want the full picture of the AD 79 eruption.</div>
      <h3 id="pompeii-herculaneum-vesuvius">3. Pompeii + Herculaneum + Vesuvius: the volcano day</h3>
      {{vesuvius}}
      <div><strong>What it adds:</strong> Climb the volcano that caused it all. A road winds most of the way up Vesuvius, and a gravel path leads to the crater rim. From the top, you look down into the crater and out across the whole Bay of Naples.</div>
      <div><strong>Our tour:</strong> Our <a href="/tours/pompeii-herculaneum-vesuvius">Pompeii, Herculaneum and Vesuvius</a> day trip is a private tour for up to 8 guests. It includes the high-speed train, a private driver in Naples, all three entry tickets, local archaeologist and volcanologist guides, and a packed lunch. Your driver takes you most of the way up the volcano. A 30-minute guided climb then brings you to the rim. You board the train at Roma Termini yourself, or you can add an optional hotel pickup and transfer to Termini.</div>
      <div><strong>Best for:</strong> Active travellers and families with older kids. Wear proper shoes; the crater path is steep and dusty.</div>
      <h3 id="pompeii-amalfi-coast-positano">4. Pompeii + Amalfi Coast + Positano: ruins and the coast road</h3>
      {{positano}}
      <div><strong>What it adds:</strong> The Amalfi Coast drive is one of the most famous roads in Europe. It clings to cliffs above the sea and passes villages stacked up the hillsides. It ends in Positano, with its pastel houses tumbling down to the beach.</div>
      <div><strong>Our tour:</strong> Our <a href="/tours/pompeii-amalfi-coast-positano">Pompeii, Amalfi Coast and Positano</a> day trip is a private tour for your own party. Your private driver meets you off the high-speed train in Naples. A local archaeologist guides you through Pompeii in the morning, covering about 4 km on uneven paving. After lunch overlooking the Bay of Naples, your driver takes the coast road, with photo stops along the way. You get free time in Positano, then drive back to Naples for the evening train to Rome. Train tickets, the driver, Pompeii entry with a guide, and lunch are included. Drinks in Positano and tips aren't. Hotel pickup and transfer to Termini are available as an option.</div>
      <div><strong>Best for:</strong> First-time visitors who want a southern Italy highlights reel in one day.</div>
      <h3 id="pompeii-sorrento-capri">5. Pompeii + Sorrento + Capri: the longest day</h3>
      {{capri}}
      <div><strong>What it adds:</strong> Sorrento sits on cliffs above the sea, famous for its lemons and limoncello. From there, a ferry takes you to Capri, the island of the Blue Grotto, the Faraglioni rocks and the chic Piazzetta.</div>
      <div><strong>Our tour:</strong> Our <a href="/tours/pompeii-sorrento-capri">Pompeii, Sorrento and Capri</a> day trip is our longest, at about 12 hours. Your driver meets you in Naples, and you visit Pompeii with a local guide. Then you head down the peninsula to Sorrento for the crossing to Capri. Like all our tours, it's private, just for your party.</div>
      <div><strong>Best for:</strong> Travellers with only one free day who would rather see everything briefly than nothing at all. Expect a long day.</div>
      <h2 id="at-a-glance">Our Pompeii day trips at a glance</h2>
      <div>Every tour includes the high-speed train from Rome, a private driver in Naples and a local guide at Pompeii. Every tour is private, just for your party, and you can add an optional hotel pickup and transfer to Roma Termini.</div>
      <div class="table-scroll"><table>
        <thead><tr><th scope="col">Tour</th><th scope="col">Duration from Rome</th><th scope="col">Best for</th></tr></thead>
        <tbody>
          <tr><td>Pompeii + Oplontis</td><td>10 hrs</td><td>Art lovers and quieter sites</td></tr>
          <tr><td>Pompeii + Herculaneum + Oplontis</td><td>10 hrs</td><td>History enthusiasts</td></tr>
          <tr><td>Pompeii + Herculaneum + Vesuvius</td><td>10 hrs</td><td>Active travellers</td></tr>
          <tr><td>Pompeii + Amalfi Coast + Positano</td><td>10 hrs</td><td>Scenery and first-time visitors</td></tr>
          <tr><td>Pompeii + Sorrento + Capri</td><td>12 hrs</td><td>Seeing the most in one day</td></tr>
        </tbody>
      </table></div>
      <div><strong>Why take our tour:</strong> your train tickets and entries are sorted in advance. A private driver meets you in Naples and handles every connection, and a local guide explains what you're looking at. This is what makes combinations like Vesuvius, Amalfi or Capri possible in a single day.</div>
      <h2 id="which-day-trip-is-right-for-you">Which day trip is right for you?</h2>
      <ul>
        <li><strong>Love archaeology?</strong> Pompeii + Herculaneum + Oplontis.</li>
        <li><strong>Want adventure?</strong> Pompeii + Herculaneum + Vesuvius, with a climb to the crater rim.</li>
        <li><strong>Here for the scenery?</strong> Pompeii + the Amalfi Coast and Positano.</li>
        <li><strong>Want a bit of everything?</strong> Pompeii + Sorrento and Capri.</li>
      </ul>
      <h2 id="practical-tips">Practical tips for the day</h2>
      <ul>
        <li><strong>Get to Roma Termini in good time.</strong> There's no meeting point at the station: you board the train yourself, and your driver meets you in Naples. Or book our optional hotel pickup, and we'll take you from your hotel to the station.</li>
        <li><strong>Wear proper shoes.</strong> Pompeii's streets are paved with big, uneven basalt blocks with deep ruts from cart wheels. Trainers with grip are far better than sandals.</li>
        <li><strong>Bring sun protection.</strong> There is little shade, and summer temperatures regularly pass 30°C. Your driver provides water for the day, and there are drinking fountains inside the site.</li>
        <li><strong>Pack light.</strong> Large backpacks have to go in the cloakroom at the entrance to Pompeii.</li>
        <li><strong>Choose your season.</strong> April to October brings long days but heat and crowds. November to March is cooler and quieter. Spring and early autumn are the sweet spot.</li>
        <li><strong>Mind the first Sunday of the month.</strong> Entry to Pompeii is free that day for everyone, which brings big crowds.</li>
        <li><strong>Note the closing days.</strong> Pompeii is closed on 25 December, 1 January and 1 May unless the park announces otherwise.</li>
        <li><strong>Tell us about mobility needs when you book.</strong> Pompeii has a signposted step-free route, but much of the site is uneven and hard going for wheelchairs and pushchairs.</li>
      </ul>
      <div>Whichever you choose, you'll stand where Romans stood the morning before Vesuvius erupted. Then you'll be back in Rome in time for dinner.</div>
  YAML

  # Appended to the papal gardens post, so its readers find this one.
  GARDENS_RELATED = %(<div><strong>Related reading:</strong> <a href="/blog/#{POST["slug"]}">Pompeii day trips from Rome by train</a>, ) +
                    %(with ways to add Herculaneum, Vesuvius, the Amalfi Coast or Capri to your day.</div>)

  FIELDS = %w[slug title excerpt meta_title meta_description region topics
              cta_heading cta_text cta_links newsletter_heading newsletter_text footnote].freeze

  def up
    if Post.exists?(slug: POST["slug"])
      say "#{POST["slug"]}: blog post already exists, skipped"
      return
    end

    post = Post.create!(**POST.slice(*FIELDS).symbolize_keys,
                        hero_image_alt: POST.dig("hero_image", "alt"), hero_image_caption: POST.dig("hero_image", "caption"),
                        body: body_with_images, published_at: Time.zone.parse(POST["published_at"].to_s), status: "published")
    post.hero_image.attach(analyzed_blob(POST["hero_image"]))
    # Stamped with its publication date, so the byline shows that date rather than "Updated" today.
    post.update_columns(created_at: post.published_at, updated_at: post.published_at)
    say "#{post.title}: added to the blog"

    list_on_tour_pages(post)
    link_from_gardens_post
  end

  def down
    post = Post.find_by(slug: POST["slug"]) or return
    PlanningArticle.where(article_type: "BlogPost", article_id: post.id).delete_all
    if (gardens = Post.find_by(slug: GARDENS_SLUG))
      updated_at = gardens.updated_at
      gardens.update!(body: gardens.body.body.to_html.sub(GARDENS_RELATED, ""))
      gardens.update_columns(updated_at:)
    end
    post.destroy!
  end

  private

  # Last under "Further reading" on each Pompeii-from-Rome tour page.
  def list_on_tour_pages(post)
    Tour.where(slug: TOUR_SLUGS).find_each do |tour|
      position = PlanningArticle.where(tour_id: tour.id).maximum(:position).to_i + 1
      PlanningArticle.create!(tour_id: tour.id, article_type: "BlogPost", article_id: post.id, position:)
      say "#{tour.slug}: lists the post under Further reading"
    end
  end

  def link_from_gardens_post
    gardens = Post.find_by(slug: GARDENS_SLUG) or return say("#{GARDENS_SLUG}: not found, no related reading added")
    html = gardens.body.body.to_html
    return if html.include?("/blog/#{POST["slug"]}")

    # A small addition, not a revision: the post keeps its date rather than showing "Updated" today.
    updated_at = gardens.updated_at
    gardens.update!(body: "#{html}\n#{GARDENS_RELATED}")
    gardens.update_columns(updated_at:)
    say "#{GARDENS_SLUG}: related reading added"
  end

  # Swaps each {{name}} placeholder for an ActionText attachment of the uploaded photo with its caption, and each
  # {{a+b}} for a gallery: those photos side by side, without captions.
  def body_with_images
    POST["body"].gsub(/\{\{([\w+]+)\}\}/) do
      names = Regexp.last_match(1).split("+")
      if names.one?
        attachment(POST["images"].fetch(names.first))
      else
        "<div>#{names.map { attachment(POST["images"].fetch(_1), gallery: true) }.join}</div>"
      end
    end
  end

  def attachment(image, gallery: false)
    blob = analyzed_blob(image)
    %(<action-text-attachment sgid="#{blob.attachable_sgid}" content-type="image/webp" ) +
      (gallery ? %(presentation="gallery" ) : %(caption="#{ERB::Util.h(image["caption"])}" )) +
      %(filename="#{ERB::Util.h(blob.filename.to_s)}"></action-text-attachment>)
  end

  # The photo uploaded now, not when the migration's transaction commits, so its size can be read for the page's
  # width and height attributes. Its alt text goes in the blob's metadata.
  def analyzed_blob(image)
    path = Rails.root.join(IMAGE_DIR, image["file"])
    ActiveStorage::Blob.create_and_upload!(io: path.open, filename: path.basename.to_s, content_type: "image/webp",
                                           metadata: { "alt" => image["alt"] }).tap(&:analyze)
  end
end
