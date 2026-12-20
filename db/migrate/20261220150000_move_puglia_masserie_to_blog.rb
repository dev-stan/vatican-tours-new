# Moves "The Art of Staying in Puglia: 6 Exceptional Masserie" from the newsletter (/newsletter/best-masserie-in-puglia)
# to the blog (/blog/best-masserie-in-puglia), filed under Puglia and Basilicata, with the redesigned story: Nicolo de
# Santis's first-person introduction to the masseria, six estates each with a label, a "Best for" line and a link to its
# official website, what a stay is like, planning tips and a call to action. Tour pages that listed the newsletter
# article under "Further reading" list the blog post instead, and the newsletter article is then deleted; its old
# address 301s to the blog post (config/routes.rb).
#
# SEO notes applied: meta title and description, a descriptive hero alt, an id on every section and masseria heading,
# internal links to /puglia-basilicata-tours and /plan-your-trip/, and the official websites as external links in a new
# tab. Still to check before go-live (from the editor's review copy): the new copy (opening, "Why I send everyone to a
# masseria", the planning tips) with Nicolo; drive and airport times; reuse rights for the photos, all from the source
# article; larger files for Torre Coccaro (both photos are only 514 px wide) and Calderisi (547 px); a photo of
# Il Frantoio, which has none.
#
# The content is frozen here so later edits elsewhere can't change what this migration does. If the blog post already
# exists it is left alone. Photos are paths under app/assets/images; in the body, {{name}} becomes an inline photo,
# uploaded as an Active Storage blob (its alt text in the blob's metadata) and embedded as an ActionText attachment.
# Each masseria opens with <div class="kicker"> and closes with <div class="best-for"> (app/assets/tailwind/application.css).
class MovePugliaMasserieToBlog < ActiveRecord::Migration[8.1]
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

  class Article < ActiveRecord::Base
    self.table_name = "newsletter_articles"
    def self.polymorphic_name = "NewsletterArticle"

    has_rich_text :body
    has_one_attached :hero_image
    has_one_attached :promo_image
  end

  class PlanningArticle < ActiveRecord::Base
    self.table_name = "planning_articles"
  end

  class PromotedTour < ActiveRecord::Base
    self.table_name = "promoted_tours"
  end

  IMAGE_DIR = "app/assets/images"
  SLUG = "best-masserie-in-puglia"

  POST = YAML.safe_load(<<~'YAML')
    slug: best-masserie-in-puglia
    title: "The Art of Staying in Puglia: 6 Exceptional Masserie"
    published_at: 2026-12-18 00:00
    excerpt: In Puglia, the place you sleep can be the best part of the trip. A licensed Bari guide picks six masserie, the fortified farm estates of the south, from 16th-century towers to contemporary design.
    meta_title: "6 Best Masserie in Puglia: Where to Stay | Vatican Tours Inc"
    meta_description: "A licensed guide in Bari picks six exceptional masserie in Puglia, from fortified 16th-century farmhouses to contemporary retreats, with tips for planning your stay."
    region: Puglia and Basilicata
    topics: Where to stay, Food & wine
    author_name: Nicolo de Santis
    author_role: licensed guide in Bari
    hero_image:
      file: newsletter/puglia-masserie-06-torre-maizza-olive-grove.webp
      alt: The white tower of Masseria Torre Maizza behind rows of ancient olive trees, with the Adriatic Sea beyond
      caption: In Puglia, the place you sleep can be the best part of the trip.
    images:
      moroseta_courtyard:
        file: newsletter/puglia-masserie-04-moroseta-courtyard.webp
        alt: A gravel courtyard with small trees, enclosed by white stone walls, at Masseria Moroseta
        caption: "The sheltered courtyard of Masseria Moroseta: stone, white walls and olive trees."
      coccaro_tower:
        file: newsletter/puglia-masserie-01-torre-coccaro-tower.webp
        alt: The floodlit white stone tower of Masseria Torre Coccaro at dusk
        caption: The 16th-century tower of Masseria Torre Coccaro at dusk.
      coccaro_pool:
        file: newsletter/puglia-masserie-02-torre-coccaro-pool.webp
        alt: Aerial view of the pool at Masseria Torre Coccaro, lined with white parasols and surrounded by gardens
        caption: The pool at Torre Coccaro, framed by gardens.
      san_domenico:
        file: newsletter/puglia-masserie-03-san-domenico-estate.webp
        alt: Aerial view of the white buildings of Masseria San Domenico among palms and olive groves
        caption: Masseria San Domenico among the olive groves near the Adriatic.
      moroseta_pool:
        file: newsletter/puglia-masserie-05-moroseta-pool.webp
        alt: The white-stone house of Masseria Moroseta above a dry-stone wall, with deckchairs and a pool in front
        caption: White-stone architecture and the pool at Moroseta.
      maizza_suite:
        file: newsletter/puglia-masserie-07-torre-maizza-suite.webp
        alt: A bright suite at Masseria Torre Maizza with a vaulted ceiling, a double bed and a sitting area
        caption: A vaulted suite at Torre Maizza.
      calderisi:
        file: newsletter/puglia-masserie-08-calderisi-courtyard.webp
        alt: The white buildings of Masseria Calderisi around a courtyard, with a pergola-covered restaurant terrace
        caption: The courtyard and restaurant terrace at Masseria Calderisi.
      polignano:
        file: newsletter/puglia-masserie-09-polignano-a-mare.webp
        alt: The white houses of Polignano a Mare on limestone cliffs above a turquoise cove
        caption: Polignano a Mare, a short drive from the masserie of the Valle d’Itria.
    cta_heading: Let me plan your days in Puglia
    cta_text: "I can match you with the right masseria and build private, guided days around it: the whitewashed hill towns, the trulli of Alberobello, the cave city of Matera, and the wines and olive oils of the region, at a relaxed pace, as a day trip or a longer journey."
    cta_links:
      Help plan my trip →: /plan-your-trip/
      See our Puglia & Basilicata tours →: /puglia-basilicata-tours
    newsletter_heading: Stay Close to Italy
    newsletter_text: A little inspiration from Italy, delivered monthly. Local stories, hidden corners and insider insights from the people who know Italy best.
    footnote: Photos from the masserie featured. Facilities and services change from season to season, so check each masseria’s current offer before booking.
    body: |
      <div>The gate opens onto a white courtyard, the walls still warm from the afternoon. Beyond them, olive trees older than most of Europe’s cathedrals run in silver rows towards the sea. Somebody is setting a long table under the arches. <strong>Five centuries ago this was a working farm with a watchtower against pirates. Tonight it is where you have dinner.</strong></div>
      <h2 id="why-i-send-everyone-to-a-masseria">Why I send everyone to a masseria</h2>
      <div>As a licensed guide in Bari, I spend my days showing travellers around Puglia. When people ask me where to stay, they expect me to name a hotel. Instead I tell them about the <strong>masseria</strong>, the fortified farm estate that has shaped this countryside for centuries.</div>
      <div>Limestone walls, olive groves, food from the land and a slower kind of hospitality: a masseria tells the story of the region better than any museum. You do not just stay in Puglia. You live in it for a few days.</div>
      <h2 id="what-exactly-is-a-masseria">What exactly is a masseria?</h2>
      <div>A masseria is a traditional rural estate, typical of Puglia and the south of Italy. For centuries it was two things at once: a family home and a working farm. Most were built between the 16th and 19th centuries, some even earlier, and their shape followed the needs of farm life. Near the coast it also followed fear. Raids from the sea were a real threat, so many estates have towers, thick walls and very few windows on the ground floor.</div>
      <div>A typical masseria gathered everything around an inner courtyard:</div>
      <ul>
        <li><strong>The main house</strong>, often fortified, where the owner’s family lived.</li>
        <li><strong>Stables, barns and storerooms</strong> for animals, grain and tools.</li>
        <li><strong>Gardens, orchards and olive groves</strong> stretching out from the walls.</li>
        <li>Sometimes <strong>a small chapel</strong> or <strong>an underground olive press</strong>, carved into the rock.</li>
      </ul>
      <div>They are built from local limestone, with whitewashed façades, stone arches and vaulted ceilings that keep the rooms cool in August. Today many have been restored as boutique hotels and country retreats. The best of them never lost their link to the land: they still press their own oil, grow their own vegetables and cook the way the region has always cooked.</div>
      <blockquote>Staying in a masseria is not a novelty hotel night. It is the closest you can get to the history and daily life of Puglia.</blockquote>
      {{moroseta_courtyard}}
      <h2 id="six-exceptional-masserie">Six exceptional masserie</h2>
      <div>Most of my favourites sit in the countryside between <strong>Fasano</strong> and <strong>Ostuni</strong>, about an hour’s drive south of Bari, where the olive groves of the plain meet the Adriatic and the hills of the Valle d’Itria begin.</div>
      <div class="kicker">1 of 6 · Fortified farmhouse · Spa · Beach club</div>
      <h3 id="masseria-torre-coccaro">Masseria Torre Coccaro</h3>
      <div class="note">Savelletri di Fasano, Brindisi · <a href="https://masseriatorrecoccaro.com/en/" target="_blank" rel="noopener">Official website</a></div>
      {{coccaro_tower}}
      <div>Built in the 16th century, Torre Coccaro is the masseria in its most classic form: a fortified farmhouse with a historic tower, thick limestone walls and quiet courtyards, wrapped in ancient olive trees. It is still run by a family, and you feel it.</div>
      <div>The rooms and suites have been restored with care, and there is a lot to do without leaving the estate: a spa set inside a cave, restaurants serving Puglian cooking, cooking classes and olive-oil experiences, and a beach club on the Adriatic.</div>
      {{coccaro_pool}}
      <div class="best-for">Best for: first-timers who want the full masseria experience, from the tower to the beach.</div>
      <div class="kicker">2 of 6 · Medieval watchtower · Sea · Golf</div>
      <h3 id="masseria-san-domenico">Masseria San Domenico</h3>
      <div class="note">Savelletri di Fasano, Brindisi · <a href="https://www.masseriasandomenico.com/" target="_blank" rel="noopener">Official website</a></div>
      {{san_domenico}}
      <div>San Domenico began life as a medieval watchtower connected to the Knights of Malta, built to watch the sea for raiders. Today it feels more like an aristocratic country house than a hotel.</div>
      <div>It sits among olive groves just back from the coast, with refined rooms, a large seawater pool, a thalassotherapy centre and a golf course next door. It is elegant, calm and very easy to love.</div>
      <div class="best-for">Best for: wellness, golf and long, quiet days by the water.</div>
      <div class="kicker">3 of 6 · Organic estate · Olive oil · Country cooking</div>
      <h3 id="masseria-il-frantoio">Masseria Il Frantoio</h3>
      <div class="note">Ostuni, Brindisi · <a href="https://www.masseriailfrantoio.it/" target="_blank" rel="noopener">Official website</a></div>
      <div>Il Frantoio dates from around 1500 and sits at the centre of a large organic estate of olive groves and gardens outside Ostuni. The name means “the olive mill”, and the oil is the point.</div>
      <div>Guests can visit the historic mill and taste the extra-virgin olive oil pressed from the estate’s own trees, and the kitchen cooks the regional dishes of the area around it. This is the masseria for people who travel through their stomach.</div>
      <div class="best-for">Best for: food lovers and anyone curious about how real Puglian olive oil is made.</div>
      <div class="kicker">4 of 6 · Contemporary design · Sustainable · Olive groves</div>
      <h3 id="masseria-moroseta">Masseria Moroseta</h3>
      <div class="note">Ostuni, Brindisi · <a href="https://www.masseriamoroseta.it/" target="_blank" rel="noopener">Official website</a></div>
      {{moroseta_pool}}
      <div>Moroseta is a modern answer to an old question. It was built recently, but with local stone and traditional building methods, so its clean white forms and sheltered courtyard feel completely at home in the landscape.</div>
      <div>Around it are five hectares of organically farmed olive groves, with views towards Ostuni and the Adriatic. The focus is on simplicity, sense of place and building lightly on the land. Design lovers, this one is for you.</div>
      <div class="best-for">Best for: design, calm and a smaller, more personal stay.</div>
      <div class="kicker">5 of 6 · 16th-century estate · Rocco Forte · Beach club</div>
      <h3 id="masseria-torre-maizza">Masseria Torre Maizza</h3>
      <div class="note">Savelletri di Fasano, Brindisi · <a href="https://www.roccofortehotels.com/hotels-and-resorts/masseria-torre-maizza/" target="_blank" rel="noopener">Official website</a></div>
      {{maizza_suite}}
      <div>Part of the Rocco Forte Hotels collection, Torre Maizza is a 16th-century estate renovated for modern luxury. Ancient olive trees surround it on every side, with the sea just beyond.</div>
      <div>Rooms and suites are beautifully designed, often under the original vaulted ceilings. There are gardens, a poolside restaurant, a rooftop bar, a spa, golf and a private beach club. It is polished, glamorous and still unmistakably Puglian.</div>
      <div class="best-for">Best for: travellers who want five-star service in a historic setting.</div>
      <div class="kicker">6 of 6 · 17th-century estate · Boutique · Valle d’Itria</div>
      <h3 id="masseria-calderisi">Masseria Calderisi</h3>
      <div class="note">Savelletri di Fasano, Brindisi · <a href="https://www.masseriacalderisi.com/" target="_blank" rel="noopener">Official website</a></div>
      {{calderisi}}
      <div>Calderisi stands on an estate that goes back to the 17th century. The old stables and the tower have been turned into stylish rooms and suites, so you sleep in the very spaces that once ran the farm.</div>
      <div>It has a boutique feel, with gardens, a pool and a restaurant that cooks with local ingredients. It is also a very practical base: the Valle d’Itria and the Adriatic coast are both close by.</div>
      <div class="best-for">Best for: exploring the region by day and coming back to somewhere small and stylish.</div>
      <h2 id="experience-the-real-puglia">Experience the real Puglia</h2>
      {{polignano}}
      <div>Italy has no shortage of beautiful hotels. What makes a masseria different is how closely it is tied to its surroundings. The appeal is not the thread count. It is the rhythm of the day: a slow breakfast under the olive trees, a lunch built on whatever the garden gave that morning, an afternoon by the pool, and an evening tasting Primitivo and Negroamaro as the stone turns pink.</div>
      <div>From a masseria near Fasano you are close to <a href="/puglia-basilicata-tours">everything I love to show my guests</a>: the white town of Ostuni, the trulli of Alberobello, Locorotondo and Cisternino in the Valle d’Itria, and the cliffs of Polignano a Mare. Matera, the cave city of Basilicata, is an easy day trip too.</div>
      <div><strong>Sometimes the most memorable part of a trip is where you stay.</strong></div>
      <h2 id="planning-tips">Planning tips</h2>
      <ul>
        <li><strong>Best season:</strong> late spring and early autumn are ideal: warm days, quieter roads and the countryside at its greenest or most golden. July and August are hot and busy.</li>
        <li><strong>Book early for summer.</strong> Many masserie have only a few dozen rooms, and the best fill months ahead.</li>
        <li><strong>Rent a car, or book a driver.</strong> Masserie are deep in the countryside. Public transport will not get you to the gate.</li>
        <li><strong>Choose by mood:</strong> the big estates for spas, golf and beach clubs; the smaller ones for quiet, design and olive oil.</li>
        <li><strong>Stay at least two nights.</strong> The magic of a masseria is the slow pace. One night is just a hotel.</li>
        <li><strong>Eat in at least once.</strong> Many masserie cook with their own oil and produce. It is often the best meal of the trip.</li>
        <li><strong>Fly into Bari or Brindisi.</strong> Both airports are within about an hour of the Fasano–Ostuni area.</li>
      </ul>
      <div>If you only have time for one night outside the city, spend it among the olive trees. <strong>Bring an appetite.</strong></div>
  YAML

  FIELDS = %w[slug title excerpt meta_title meta_description region topics author_name author_role
              cta_heading cta_text cta_links newsletter_heading newsletter_text footnote].freeze

  def up
    if Post.exists?(slug: SLUG)
      say "#{SLUG}: blog post already exists, skipped"
      return
    end

    post = Post.create!(**POST.slice(*FIELDS).symbolize_keys,
                        hero_image_alt: POST.dig("hero_image", "alt"), hero_image_caption: POST.dig("hero_image", "caption"),
                        body: body_with_images, published_at: Time.zone.parse(POST["published_at"].to_s), status: "published")
    post.hero_image.attach(analyzed_blob(POST["hero_image"]))
    # Stamped with its publication date, so the byline shows that date rather than "Updated" today.
    post.update_columns(created_at: post.published_at, updated_at: post.published_at)
    say "#{post.title}: added to the blog"

    retire_newsletter_article(post)
  end

  def down
    raise ActiveRecord::IrreversibleMigration, "the newsletter article was deleted; restore it from a backup"
  end

  private

  # Hands the newsletter article's tour-page links and booking buttons to the blog post, then deletes it.
  def retire_newsletter_article(post)
    article = Article.find_by(slug: SLUG) or return say("#{SLUG}: no newsletter article to remove")

    moved = PlanningArticle.where(article_type: "NewsletterArticle", article_id: article.id)
                           .update_all(article_type: "BlogPost", article_id: post.id, updated_at: Time.current)
    PromotedTour.where(post_type: "NewsletterArticle", post_id: article.id)
                .update_all(post_type: "BlogPost", post_id: post.id, updated_at: Time.current)
    article.destroy!
    say "#{SLUG}: newsletter article removed, #{moved} tour page links now point to the blog post"
  end

  # Swaps each {{name}} placeholder for an ActionText attachment of the uploaded photo.
  def body_with_images
    POST["body"].gsub(/\{\{(\w+)\}\}/) do
      image = POST["images"].fetch(Regexp.last_match(1))
      blob = analyzed_blob(image)
      %(<action-text-attachment sgid="#{blob.attachable_sgid}" content-type="image/webp" ) +
        %(filename="#{ERB::Util.h(blob.filename.to_s)}" caption="#{ERB::Util.h(image["caption"])}"></action-text-attachment>)
    end
  end

  # The photo uploaded now, not when the migration's transaction commits, so its size can be read for the page's
  # width and height attributes. Its alt text goes in the blob's metadata.
  def analyzed_blob(image)
    path = Rails.root.join(IMAGE_DIR, image["file"])
    ActiveStorage::Blob.create_and_upload!(io: path.open, filename: path.basename.to_s, content_type: "image/webp",
                                           metadata: { "alt" => image["alt"] }).tap(&:analyze)
  end
end
