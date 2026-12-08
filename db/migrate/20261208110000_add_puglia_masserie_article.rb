# Adds "The Art of Staying in Puglia: 6 Exceptional Masserie" newsletter article: an introduction to the masseria, the
# historic fortified farm estate of Puglia, and six of the best to stay in. The content is frozen here so later edits
# elsewhere can't change what this migration does. If the post already exists it is left alone. Instead of a tour, the
# article promotes the Puglia tab of the home page (/?region=puglia-and-basilicata). Photos live in
# app/assets/images/newsletter. In the body, a line {{name}} becomes an inline photo: the image is uploaded as an Active
# Storage blob and embedded as an ActionText attachment with its caption.
class AddPugliaMasserieArticle < ActiveRecord::Migration[8.1]
  # The model as it was when this migration was written.
  class Article < ActiveRecord::Base
    self.table_name = "newsletter_articles"
    def self.polymorphic_name = "NewsletterArticle"

    has_rich_text :body
    has_one_attached :hero_image
    has_one_attached :promo_image
  end

  IMAGE_DIR = "app/assets/images/newsletter"

  ARTICLE = YAML.safe_load(<<~'YAML')
    slug: best-masserie-in-puglia
    title: "The Art of Staying in Puglia: 6 Exceptional Masserie"
    published_at: 2026-12-08 00:00
    excerpt: Limestone walls, ancient olive groves, regional cooking and thoughtful hospitality. Six historic farm estates where a stay becomes a way to experience the real Puglia.
    meta_title: "6 Best Masserie in Puglia: Historic Farmhouse Hotels"
    meta_description: Six exceptional masserie in Puglia, from historic fortified farmhouses to contemporary countryside retreats. Experience authentic Italian hospitality.
    hero_image: puglia-masserie-hero-masseria-among-olive-groves.webp
    promo_image: alberobello-italy.webp
    promo_url: /?region=puglia-and-basilicata
    promo_title: Private Puglia and Basilicata Tours
    promo_text: |
      Whitewashed hill towns, the trulli of Alberobello, the cave city of Matera and the wines and olive oils of the south, explored privately with a local guide.

      Day trips or a few days at your own pace, easily combined with a stay in a masseria.
    promo_button: Explore our Puglia tours
    images:
      coccaro_tower:
        file: puglia-masserie-01-torre-coccaro-tower.webp
        caption: The 16th-century tower of Masseria Torre Coccaro at dusk
      coccaro_pool:
        file: puglia-masserie-02-torre-coccaro-pool.webp
        caption: The pool at Torre Coccaro, framed by gardens
      san_domenico:
        file: puglia-masserie-03-san-domenico-estate.webp
        caption: Masseria San Domenico among the olive groves near the Adriatic
      moroseta_courtyard:
        file: puglia-masserie-04-moroseta-courtyard.webp
        caption: The sheltered courtyard of Masseria Moroseta
      moroseta_pool:
        file: puglia-masserie-05-moroseta-pool.webp
        caption: White-stone architecture and the pool at Moroseta
      maizza_grove:
        file: puglia-masserie-06-torre-maizza-olive-grove.webp
        caption: Ancient olive trees and the sea beyond Masseria Torre Maizza
      maizza_suite:
        file: puglia-masserie-07-torre-maizza-suite.webp
        caption: A vaulted suite at Torre Maizza
      calderisi:
        file: puglia-masserie-08-calderisi-courtyard.webp
        caption: The courtyard and restaurant terrace at Masseria Calderisi
      polignano:
        file: puglia-masserie-09-polignano-a-mare.webp
        caption: Polignano a Mare, a short drive from the masserie of the Valle d’Itria
    body: |
      <div><em>A journey into the historic farm estates of southern Italy, where limestone architecture, ancient olive groves, regional cooking and thoughtful hospitality tell the story of Puglia.</em></div>
      <h2>What Exactly Is a Masseria?</h2>
      <div>The word <em>masseria</em> refers to a traditional rural estate, characteristic of Puglia and other parts of southern Italy. For centuries, these properties were at the heart of agricultural life, serving as both family residences and working farms.</div>
      <div>Many developed between the 16th and 19th centuries, although some have older origins. Their architecture was shaped by the practical demands of rural life and, in certain coastal areas, the need to defend against raids. A traditional masseria might include a fortified main residence, stables, barns, storage rooms, an internal courtyard, gardens, orchards and olive groves. Some estates also had a chapel or an underground olive press.</div>
      <div>Built largely from local limestone, masserie are often recognised by thick walls, whitewashed façades, stone arches and vaulted ceilings. Today, many have been carefully restored as boutique hotels and countryside retreats. The most compelling examples retain a connection with the land through local food, olive oil, wine and agricultural traditions.</div>
      <blockquote>Staying in a masseria is more than choosing an unusual hotel. It is an opportunity to experience a distinctive part of Puglia’s history and way of life.</blockquote>
      <h2>Six Exceptional Masserie to Discover</h2>
      <div>The following selection brings together six different expressions of the masseria: historic luxury, agricultural heritage, contemporary architecture and relaxed country hospitality.</div>
      <h3>1. Masseria Torre Coccaro</h3>
      <div><em>Savelletri di Fasano, Brindisi</em></div>
      {{coccaro_tower}}
      <div>A former 16th-century fortified farmhouse, Torre Coccaro is one of the best-known luxury masserie in Puglia. Its historic tower, thick limestone walls and traditional courtyards recall the estate’s rural and defensive past.</div>
      <div>Today, it is a family-run retreat among centuries-old olive trees, with restored rooms and suites, a cave spa, Puglian dining and a beach club on the Adriatic. The property also presents opportunities to explore local traditions, including cooking and olive-oil experiences.</div>
      {{coccaro_pool}}
      <div><strong>The experience:</strong> a memorable introduction to the masseria lifestyle, combining history, gastronomy and seaside relaxation.</div>
      <div><a href="https://masseriatorrecoccaro.com/en/">Visit the official website →</a></div>
      <h3>2. Masseria San Domenico</h3>
      <div><em>Savelletri di Fasano, Brindisi</em></div>
      {{san_domenico}}
      <div>With origins as a medieval watchtower associated with the Knights of Malta, Masseria San Domenico has the atmosphere of an aristocratic country residence. Set among olive groves close to the sea, the property is known for its refined rooms, seawater swimming pool, thalassotherapy facilities and golf. Its historic setting and wellness offering make it a particularly established luxury address in the region.</div>
      <div><strong>The experience:</strong> a peaceful and sophisticated retreat for travellers seeking privacy, wellness and traditional hospitality.</div>
      <div><a href="https://www.masseriasandomenico.com/">Visit the official website →</a></div>
      <h3>3. Masseria Il Frantoio</h3>
      <div><em>Ostuni, Brindisi</em></div>
      <div>A country estate with roots reaching back to around 1500, Il Frantoio is especially appealing to travellers interested in the agricultural traditions of Puglia. The restored farmhouse sits within a large organic estate of olive groves and gardens. Its identity is closely tied to regional cuisine and the production of extra-virgin olive oil; guests can learn about the estate’s historic mill and taste oils made from its own groves.</div>
      <div><strong>The experience:</strong> an authentic countryside stay where food, olive oil and rural traditions are central to the experience.</div>
      <div><a href="https://www.masseriailfrantoio.it/">Visit the official website →</a></div>
      <h3>4. Masseria Moroseta</h3>
      <div><em>Ostuni, Brindisi</em></div>
      {{moroseta_courtyard}}
      <div>Masseria Moroseta is a contemporary interpretation of the traditional Puglian rural estate. Built with local materials and techniques inspired by historic masserie, its white-stone architecture, sheltered courtyard and simple forms sit within five hectares of organically managed olive groves. The property looks towards Ostuni and the Adriatic, and combines a strong sense of place with an environmentally conscious approach to building and living.</div>
      {{moroseta_pool}}
      <div><strong>The experience:</strong> a distinctive choice for design-conscious travellers drawn to simplicity, landscape and contemporary architecture.</div>
      <div><a href="https://www.masseriamoroseta.it/">Visit the official website →</a></div>
      <h3>5. Masseria Torre Maizza</h3>
      <div><em>Savelletri di Fasano, Brindisi</em></div>
      {{maizza_grove}}
      <div>Part of the Rocco Forte Hotels collection, Torre Maizza blends the character of a renovated 16th-century estate with contemporary luxury. Surrounded by ancient olive groves, it offers thoughtfully designed rooms and suites, gardens, a restaurant overlooking the pool, a rooftop bar, spa, golf facilities and a private beach club. It is a polished resort experience that still takes its inspiration from the Puglian countryside.</div>
      {{maizza_suite}}
      <div><strong>The experience:</strong> for travellers who want high-end hospitality while retaining a strong sense of place.</div>
      <div><a href="https://www.roccofortehotels.com/hotels-and-resorts/masseria-torre-maizza/">Visit the official website →</a></div>
      <h3>6. Masseria Calderisi</h3>
      <div><em>Savelletri di Fasano, Brindisi</em></div>
      {{calderisi}}
      <div>Set on an estate dating to the 17th century, Masseria Calderisi offers a relaxed and stylish interpretation of country hospitality. Historic buildings, including former stables and a tower, have been adapted into rooms and suites with contemporary touches. Gardens, a pool and a restaurant focused on local ingredients contribute to its intimate atmosphere, while its location makes it a useful base for exploring the Valle d’Itria and the Adriatic coast.</div>
      <div><strong>The experience:</strong> a welcoming boutique-country escape for travellers who prefer understated elegance to a large resort.</div>
      <div><a href="https://www.masseriacalderisi.com/">Visit the official website →</a></div>
      <h2>Experience the Real Puglia</h2>
      {{polignano}}
      <div>There are many beautiful hotels in Italy, but few offer such a close connection with their surroundings as the masserie of Puglia. Their appeal lies not simply in the buildings themselves, but in the lifestyle they represent: slow mornings beneath ancient olive trees, long lunches featuring local produce, afternoons by the pool and evenings spent discovering the wines and traditions of southern Italy.</div>
      <div>For visitors who want to experience more than the familiar tourist attractions, a stay in a masseria can be one of the most rewarding ways to discover Puglia.</div>
      <div><strong>Sometimes, the most memorable part of an Italian journey is not what you visit, but where you stay.</strong></div>
      <div>Explore our <a href="/?region=puglia-and-basilicata">private Puglia and Basilicata tours</a> – and let us help you make the most of your time in the south of Italy.</div>
  YAML

  def up
    if Article.exists?(slug: ARTICLE["slug"])
      say "#{ARTICLE["slug"]}: already exists, skipped"
      return
    end

    article = Article.create!(
      **ARTICLE.slice("slug", "title", "excerpt", "meta_title", "meta_description",
                      "promo_url", "promo_title", "promo_text", "promo_button").symbolize_keys,
      body: body_with_images,
      published_at: Time.zone.parse(ARTICLE["published_at"].to_s),
      status: "published"
    )

    article.hero_image.attach(image_upload(IMAGE_DIR, ARTICLE["hero_image"]))
    article.promo_image.attach(image_upload("app/assets/images/tours", ARTICLE["promo_image"]))
    say "#{article.title}: added"
  end

  def down
    Article.find_by(slug: ARTICLE["slug"])&.destroy!
  end

  private

  # Swaps each {{name}} placeholder for an ActionText attachment of the uploaded photo.
  def body_with_images
    ARTICLE["body"].gsub(/\{\{(\w+)\}\}/) do
      image = ARTICLE["images"].fetch(Regexp.last_match(1))
      blob = ActiveStorage::Blob.create_and_upload!(**image_upload(IMAGE_DIR, image["file"]))
      %(<action-text-attachment sgid="#{blob.attachable_sgid}" content-type="image/webp" ) +
        %(filename="#{ERB::Util.h(image["file"])}" caption="#{ERB::Util.h(image["caption"])}"></action-text-attachment>)
    end
  end

  def image_upload(dir, file)
    { io: Rails.root.join(dir, file).open, filename: file, content_type: "image/webp" }
  end
end
