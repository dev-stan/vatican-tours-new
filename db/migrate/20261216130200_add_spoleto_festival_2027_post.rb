# Adds the "Spoleto 2027: the Festival dei Due Mondi turns 70" blog post, filed under Umbria. The content is frozen here
# so later edits elsewhere can't change what this migration does. If the post already exists it is left alone. Photos
# live in app/assets/images/blog; in the body, a line {{name}} becomes an inline photo, uploaded as an Active Storage
# blob (its alt text in the blob's metadata) and embedded as an ActionText attachment with its caption.
class AddSpoletoFestival2027Post < ActiveRecord::Migration[8.1]
  # The model as it was when this migration was written.
  class Post < ActiveRecord::Base
    self.table_name = "blog_posts"
    def self.polymorphic_name = "BlogPost"

    has_rich_text :body
    has_one_attached :hero_image
  end

  IMAGE_DIR = "app/assets/images/blog"

  POST = YAML.safe_load(<<~'YAML')
    slug: spoleto-festival-dei-due-mondi-2027
    title: "Spoleto 2027: the Festival dei Due Mondi turns 70"
    published_at: 2026-12-16 00:00
    excerpt: In 2027 the Festival of Two Worlds in Spoleto celebrates its 70th edition. The dates, what makes this year special and how to plan your trip to Umbria.
    meta_title: "Spoleto Festival dei Due Mondi 2027: Dates & Travel Tips"
    meta_description: The Festival dei Due Mondi in Spoleto turns 70 in 2027. Dates (25 June to 11 July), highlights and how to plan your trip to Umbria.
    region: Umbria
    topics: Festivals, Planning ahead
    hero_image:
      file: spoleto-umbria-old-town-skyline.webp
      alt: Spoleto old town on a hillside in Umbria, Italy, with the cathedral bell tower, cypress trees and medieval walls
      caption: "Spoleto, Umbria: the stage for the Festival dei Due Mondi since 1958."
    images:
      performance:
        file: spoleto-festival-dei-due-mondi-performance.webp
        alt: Evening performance at an open-air theatre during the Festival dei Due Mondi in Spoleto
        caption: "17 days of opera, music, dance and theatre: 25 June to 11 July 2027."
      street:
        file: spoleto-medieval-street-centro-storico.webp
        alt: Couple walking down a narrow stone street in Spoleto's historic centre
        caption: During the festival, the whole town becomes part of the show.
      concert:
        file: spoleto-festival-concert-piazza-duomo.webp
        alt: Orchestra concert in Piazza del Duomo at night during the Spoleto Festival dei Due Mondi
        caption: The festival's traditional concert in front of Spoleto Cathedral.
      ponte:
        file: ponte-delle-torri-rocca-albornoziana-spoleto.webp
        alt: Ponte delle Torri aqueduct bridge below the Rocca Albornoziana fortress in Spoleto
        caption: The Ponte delle Torri and the Rocca Albornoziana, a short walk from the festival venues.
      villa:
        file: relais-tondini-spoleto-countryside-villa-pool.webp
        alt: Relais Tondini stone villa with swimming pool among olive groves near Spoleto
        caption: Stay in the countryside and drive in for the evening shows.
    cta_heading: Let us plan your Spoleto 2027 trip
    cta_text: Want to experience the 70th Festival dei Due Mondi without the stress? We can advise on accommodation, arrange transport, performance tickets once they're on sale, and a tailor-made Umbria itinerary around the shows you want to see.
    cta_links:
      Book a free consultation: /contact
      Plan my trip: /plan
    newsletter_heading: Be first to hear when tickets go on sale
    newsletter_text: Join our newsletter for the 2027 programme, insider tips and travel deals. Once a month, no spam.
    footnote: Dates and theme as announced by the festival at the close of the 2026 edition. Check the official website, festivaldispoleto.com, for the latest programme and ticket information.
    body: |
      <div>Every summer, a small hill town in Umbria turns into one of Europe's great stages. In 2027, the Festival dei Due Mondi (Festival of Two Worlds) in Spoleto celebrates its <strong>70th edition</strong>, and if you've ever wanted to go, this is the year.</div>
      <h2>Save the dates: 25 June – 11 July 2027</h2>
      <div>The 70th festival runs for 17 days, from <strong>Friday 25 June to Sunday 11 July 2027</strong>. After 2026's theme, <em>Radici</em> (Roots), the 2027 edition will be built around <strong>Visioni</strong> (Visions): looking forward from the festival's roots to what comes next.</div>
      <div>The full programme hasn't been announced yet. It's usually revealed in spring, with tickets going on sale soon after. Expect opera, symphonic concerts, dance, theatre and contemporary performance, staged everywhere from historic theatres to open-air piazzas.</div>
      {{performance}}
      <h2>Why the 2027 edition is special</h2>
      <ul>
        <li><strong>A milestone anniversary.</strong> Composer Gian Carlo Menotti founded the festival in 1958 as a bridge between European and American culture. That's where the "two worlds" in the name comes from. Seventy editions later, it is still one of Italy's most important performing arts festivals.</li>
        <li><strong>Momentum from a record year.</strong> The 2026 edition, the first under artistic director Daniele Cipriani, sold about 35,000 tickets to visitors from 44 countries and had the highest box office in its history. Anniversary years tend to be even busier.</li>
        <li><strong>The town itself.</strong> Spoleto is the stage. Performances spill into squares, churches and courtyards, and the whole town feels like part of the show.</li>
      </ul>
      {{street}}
      <h2>Highlights to look out for</h2>
      <ul>
        <li><strong>The closing concert in Piazza Duomo:</strong> an evening concert in front of the cathedral is a festival tradition and one of the most memorable settings in Italy.</li>
        <li><strong>Midday concerts:</strong> short, affordable daytime performances that are easy to fit around sightseeing.</li>
        <li><strong>Premieres:</strong> the festival is known for world and Italian premieres, so you may see something before anyone else does.</li>
      </ul>
      <div><em>(We'll update this post with confirmed headliners as soon as the programme is published.)</em></div>
      {{concert}}
      <h2>Beyond the festival: Spoleto and Umbria</h2>
      <div>Build in time to enjoy the town and the region:</div>
      <ul>
        <li>Walk across the <strong>Ponte delle Torri</strong>, the dramatic medieval bridge-aqueduct over the gorge.</li>
        <li>Explore the <strong>Rocca Albornoziana</strong> fortress and the Roman theatre.</li>
        <li>Take day trips to <strong>Assisi, Montefalco</strong> (for Sagrantino wine), <strong>Spello</strong> and <strong>Norcia</strong>.</li>
        <li>Plan a lazy lunch of Umbrian truffles and local olive oil between performances.</li>
      </ul>
      {{ponte}}
      <h2>Planning tips</h2>
      <ul>
        <li><strong>Book accommodation early.</strong> Spoleto is small, and festival weeks fill fast, especially in an anniversary year. Consider staying in a nearby agriturismo with a car.</li>
        <li><strong>Getting there:</strong> Spoleto is on the rail line from Rome, roughly an hour and a half by train. Rome Fiumicino and Perugia are the nearest airports.</li>
        <li><strong>Pick your dates around the programme.</strong> Opening and closing weekends are the busiest. A midweek stay can mean better prices and easier tickets.</li>
        <li><strong>Wear comfortable shoes.</strong> The old town is steep, cobbled and best explored on foot.</li>
        <li><strong>Bring a light layer.</strong> July days are hot, but evenings at outdoor venues can cool down.</li>
      </ul>
      {{villa}}
  YAML

  FIELDS = %w[slug title excerpt meta_title meta_description region topics cta_heading cta_text cta_links
              newsletter_heading newsletter_text footnote].freeze

  def up
    if Post.exists?(slug: POST["slug"])
      say "#{POST["slug"]}: already exists, skipped"
      return
    end

    post = Post.create!(**POST.slice(*FIELDS).symbolize_keys,
                        hero_image_alt: POST.dig("hero_image", "alt"), hero_image_caption: POST.dig("hero_image", "caption"),
                        body: body_with_images, published_at: Time.zone.parse(POST["published_at"].to_s), status: "published")
    post.hero_image.attach(analyzed_blob(POST["hero_image"]))
    say "#{post.title}: added"
  end

  def down
    Post.find_by(slug: POST["slug"])&.destroy!
  end

  private

  # Swaps each {{name}} placeholder for an ActionText attachment of the uploaded photo.
  def body_with_images
    POST["body"].gsub(/\{\{(\w+)\}\}/) do
      image = POST["images"].fetch(Regexp.last_match(1))
      blob = analyzed_blob(image)
      %(<action-text-attachment sgid="#{blob.attachable_sgid}" content-type="image/webp" ) +
        %(filename="#{ERB::Util.h(image["file"])}" caption="#{ERB::Util.h(image["caption"])}"></action-text-attachment>)
    end
  end

  # The photo uploaded now, not when the migration's transaction commits, so its size can be read for the page's
  # width and height attributes. Its alt text goes in the blob's metadata.
  def analyzed_blob(image)
    ActiveStorage::Blob.create_and_upload!(io: Rails.root.join(IMAGE_DIR, image["file"]).open, filename: image["file"],
                                           content_type: "image/webp", metadata: { "alt" => image["alt"] }).tap(&:analyze)
  end
end
