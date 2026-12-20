# Moves "Baia: The Roman Resort You Visit in a Wetsuit" from the newsletter (/newsletter/baia-roman-resort-you-visit-in-
# a-wetsuit) to the blog (/blog/baia-roman-resort-you-visit-in-a-wetsuit), filed under Naples, Pompeii and Amalfi
# Coast, with the redesigned story: Francesca Conti's first-person visit, the history of Baiae, bradyseism, how to see
# the park, a full day in the Campi Flegrei, tips, four new photos and a call to action. Tour pages that listed the
# newsletter article under "Further reading" list the blog post instead, and the newsletter article is then deleted;
# its old address 301s to the blog post (config/routes.rb).
#
# SEO notes applied: meta title and description, a descriptive hero alt, an id on every section heading, the Civil
# Protection source next to the bradyseism figures, and links to the Naples tours page. The copy is the editor's record
# copy, unchanged. Image rights still to confirm before go-live: the seabed marble floor (© Edoardo Ruspantini,
# permission needed, credited in its caption) and the Temple of Mercury oculus (probably Wikimedia Commons, whose
# licence usually asks for an attribution). The seafood lunch wasn't photographed at Baia, so its caption stays generic.
#
# The content is frozen here so later edits elsewhere can't change what this migration does. If the blog post already
# exists it is left alone. Photos are paths under app/assets/images; in the body, {{name}} becomes an inline photo,
# uploaded as an Active Storage blob (its alt text in the blob's metadata) and embedded as an ActionText attachment.
class MoveBaiaToBlog < ActiveRecord::Migration[8.1]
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
  SLUG = "baia-roman-resort-you-visit-in-a-wetsuit"

  POST = YAML.safe_load(<<~'YAML')
    slug: baia-roman-resort-you-visit-in-a-wetsuit
    title: "Baia: The Roman Resort You Visit in a Wetsuit"
    published_at: 2026-11-24 00:00
    excerpt: Most ancient sites ask you to stay behind the rope. This one asks you to bring fins. Snorkel over Roman mosaics in the Underwater Archaeological Park of Baia, west of Naples.
    meta_title: "Baia Underwater Park: Snorkel Roman Ruins Near Naples"
    meta_description: "Snorkel over Roman mosaics in the Underwater Archaeological Park of Baia, near Naples. History, what you’ll see and tips to plan your visit."
    region: Naples, Pompeii and Amalfi Coast
    topics: Archaeology, Outdoors
    author_name: Francesca Conti
    author_role: Italy travel advisor
    hero_image:
      file: newsletter/baia-hero-dionysus-statue-snorkeller.webp
      alt: Snorkeller swimming past a Roman statue of Dionysus underwater at Baia
      caption: Most ancient sites ask you to stay behind the rope. This one asks you to bring fins.
    images:
      mosaic:
        file: newsletter/baia-01-bikini-girls-mosaic.webp
        alt: Roman floor mosaic of young women in two-piece costumes exercising with weights, a discus and a ball
        caption: "Roman leisure in mosaic: the “bikini girls” of the Villa Romana del Casale in Sicily."
      sunken:
        file: newsletter/baia-02-sunken-town-illustration.webp
        alt: Digital illustration of a sunken Roman town, with columns, a statue on a plinth and a mosaic floor under blue water
        caption: Roman Baiae beneath the waves, as imagined in a digital illustration.
      solfatara:
        file: newsletter/baia-03-solfatara-crater.webp
        alt: The pale, steaming floor of the Solfatara crater at Pozzuoli, ringed by green wooded slopes
        caption: The Solfatara crater at Pozzuoli, part of the Campi Flegrei caldera.
      macellum:
        file: blog/baia-macellum-pozzuoli-temple-of-serapis.webp
        alt: The columns and flooded floor of the Roman Macellum of Pozzuoli, framed by palm fronds
        caption: The Macellum of Pozzuoli, the “Temple of Serapis”. Its columns record centuries of the ground sinking and rising.
      statue:
        file: newsletter/baia-04-nymphaeum-dionysus-statue.webp
        alt: A copy of a Roman statue of Dionysus on the seabed in clear blue water, with a fish swimming past
        caption: A copy of the Dionysus statue from the Nymphaeum of Claudius, in place on the seabed.
      floor:
        file: blog/baia-marble-floor-seabed-ruspantini.webp
        alt: A Roman floor of coloured marble inlay on the seabed at Baia, with a sea bream and small fish swimming above it
        caption: "A Roman marble floor on the seabed at Baia, with fish for company. Photo: © Edoardo Ruspantini."
      snorkel:
        file: newsletter/baia-05-snorkelling-tour.webp
        alt: Snorkellers in wetsuits floating face down in the bay at Baia beside an orange lifebuoy
        caption: Snorkellers in the Underwater Archaeological Park of Baia.
      castle:
        file: newsletter/baia-06-castle-view-over-the-bay.webp
        alt: View from Baia’s castle over a beach and a small headland with a red lighthouse
        caption: The view from Baia’s castle, home of the Archaeological Museum of the Campi Flegrei.
      oculus:
        file: blog/baia-temple-of-mercury-oculus.webp
        alt: Daylight pouring through the round oculus of the domed Roman hall known as the Temple of Mercury
        caption: Light through the oculus of the so-called Temple of Mercury at the Baths of Baia.
      lunch:
        file: blog/baia-seafood-lunch-by-the-harbour.webp
        alt: Grilled prawns and a glass of white wine on a restaurant table overlooking a harbour
        caption: Lunch by the harbour is part of the experience.
    cta_heading: Let us plan your day at Baia
    cta_text: I can book a glass-bottom boat, a snorkelling tour or a guided dive with authorised local operators, and build a full Campi Flegrei day around it, from the castle museum and the Roman baths to a seafood lunch by the harbour.
    cta_links:
      Help plan my trip →: /plan-your-trip/
      Check all our tours from Naples →: /naples-pompeii-amalfi-coast-tours
    newsletter_heading: Stay Close to Italy
    newsletter_text: A little inspiration from Italy, delivered monthly. Local stories, hidden corners and insider insights from the people who know Italy best.
    footnote: Bradyseism figures from the Italian Civil Protection. Tours and dives in the park run only with authorised operators, and conditions depend on the sea and the season.
    body: |
      <div>I put my face in the water, and there it was: a Roman mosaic floor, black and white tiles in a perfect geometric pattern, a few metres below me. A small fish drifted across it, as if it were walking through someone’s dining room. <strong>Two thousand years ago, someone had dinner here. Now I was floating above it in a wetsuit.</strong></div>
      <h2 id="an-archaeological-site-with-no-ropes">An archaeological site with no ropes</h2>
      <div>Most ancient sites ask you to stay behind the rope. This one asks you to bring fins.</div>
      <div>Just west of Naples, in the volcanic landscape of the <strong>Campi Flegrei</strong>, the “burning fields”, there is an archaeological park where the main street, the villas and the mosaic floors of a Roman town lie a few metres under the sea. You do not walk through it. You float over it, snorkel above it, or dive down to it. It is the <strong>Underwater Archaeological Park of Baia</strong>, and there is very little else like it anywhere in the world.</div>
      <div>I had lived in Italy for years before I finally went, and I still remember climbing back onto the boat afterwards, dripping and grinning, unable to explain to the boatman what I had just seen. He just smiled. He had heard it all before.</div>
      <h2 id="the-las-vegas-of-ancient-rome">The Las Vegas of ancient Rome</h2>
      {{mosaic}}
      <div>Two thousand years ago, <strong>Baiae</strong>, as the Romans called it, was where the empire’s elite went to relax. Senators, emperors and the very rich built luxurious seaside villas along this coast. They soaked in hot springs fed by the volcano beneath their feet, raised oysters and fish in private ponds, and threw parties that scandalised the moralists of the day. The poet Propertius described it as a den of vice. Julius Caesar, Nero and Hadrian all knew it well; Hadrian died nearby.</div>
      <div>This was not a sleepy fishing village. Nearby sat <strong>Portus Julius</strong>, a major naval harbour, and across the bay at <strong>Misenum</strong>, the imperial fleet. Baiae was the place to be seen, a mix of spa town, holiday resort and seat of power. If Rome was the office, Baiae was the weekend.</div>
      <h2 id="scandal-poetry-and-an-imperial-murder">Scandal, poetry and an imperial murder</h2>
      <div>Baiae’s reputation travelled far beyond the bay. The philosopher <strong>Seneca</strong> visited and left after a single day, calling the town a <em>deversorium vitiorum</em>, a lodging house for vices. He complained of drunks staggering along the shore, noisy boating parties and songs echoing across the water. In a famous courtroom speech, <strong>Cicero</strong> used gossip about beach parties at Baiae to attack the character of a wealthy Roman woman, knowing that his listeners would understand exactly what the name implied.</div>
      <div>Behind the parties, Baiae was also a place of power, and sometimes of danger. In AD 59, according to the historian <strong>Tacitus</strong>, Nero invited his mother Agrippina to a festival here and sent her home in a boat built to collapse at sea. She swam to safety, only to be killed at her villa soon afterwards on her son’s orders. Emperors came here to rest, but they also came to plot.</div>
      <div>That mix of luxury, gossip and politics is what makes the ruins under the water so compelling. The dining rooms you float above were never museum pieces. They were the settings for real conversations, deals and rivalries, some of which ended up in the history books.</div>
      <h2 id="a-town-that-sank-slowly">A town that sank slowly</h2>
      {{sunken}}
      <div>What makes Baia unusual is not a single catastrophe. Pompeii was buried in a day. Baia drowned over centuries.</div>
      <div>The reason is <strong>bradyseism</strong>, a slow rising and falling of the ground caused by magma and hot fluids moving beneath the Campi Flegrei caldera. After the empire declined, the coastline here gradually sank by several metres, and the sea moved in over streets, baths and gardens. The water that swallowed Baia is also what saved it: hidden from builders, farmers and looters, much of the town stayed exactly where it was.</div>
      <div>The ground is still moving today, and the same process can run in reverse. Around nearby Lake Fusaro, rising ground has recently brought the remains of a Roman villa back into view. Baia is not a frozen ruin. It is a site on a living volcano.</div>
      <h2 id="bradyseism-the-breathing-ground">Bradyseism: the breathing ground</h2>
      {{solfatara}}
      <div>Bradyseism (<em>bradisismo</em> in Italian) is not a conventional earthquake. It is a gradual raising and lowering of the ground, as if the earth were slowly breathing. In the last half-century it has been measured closely around Pozzuoli, and the figures show just how far the ground can travel:</div>
      <ul>
        <li><strong>1970–1972:</strong> the ground rose by about 1.7 metres.</li>
        <li><strong>1982–1984:</strong> the most dramatic modern episode. The ground rose by approximately 1.8–1.9 metres, with thousands of earthquakes, the strongest reaching magnitude 4.0. Thousands of residents had to be evacuated.</li>
        <li><strong>1985–2005:</strong> only then did the sinking come, as the ground gradually subsided by about 94 cm.</li>
      </ul>
      <div class="note">Source: <a href="https://rischi.protezionecivile.gov.it">Italian Civil Protection</a></div>
      <div>In other words, the fall did not cancel out the rise: two decades of sinking undid only about half of the early-1980s uplift. Repeated over many centuries, with the falls outweighing the rises, this same slow motion is what put Roman Baia beneath the sea.</div>
      <div>You can see the evidence on land, too. In Pozzuoli, the columns of the Roman market known as the <strong>Temple of Serapis</strong> carry bands of holes made by marine molluscs, high above today’s ground level: proof that the sea once rose up around them, and then fell away again.</div>
      {{macellum}}
      <h2 id="whats-down-there">What’s down there</h2>
      {{statue}}
      <div>The protected area was established in 2002 and stretches along the coast from the harbour at Baia towards Pozzuoli. The water is never deeper than about 15 metres, and much of it is far shallower, which is why snorkellers can see so much. Highlights include:</div>
      <ul>
        <li><strong>The Nymphaeum of Claudius</strong>, a grand dining hall built for the emperor, with statues lining its walls. The statues you see underwater are faithful copies; the originals were raised and are now in the Archaeological Museum of the Campi Flegrei, in the hilltop castle at Baia.</li>
        <li><strong>Villa a Protiro</strong>, a villa with a porched entrance and well-preserved mosaic and marble floors.</li>
        <li><strong>Villa dei Pisoni</strong>, believed to have belonged to the powerful Piso family before passing into imperial hands.</li>
        <li><strong>Portus Julius</strong>, the remains of the naval and commercial harbour, with its piers and warehouses.</li>
      </ul>
      <div>And the discoveries keep coming. In recent years archaeologists have uncovered a marble floor from a seaside residence and, in 2025, a well-preserved bathhouse.</div>
      {{floor}}
      <h2 id="archaeology-meets-marine-biology">Archaeology meets marine biology</h2>
      <div>The other thing that makes Baia special is that it is both an archaeological site and a nature reserve. Columns and walls have become reefs. Octopuses hide in Roman pipes. Sponges and sea fans cling to the brickwork, and shoals of small fish dart through doorways that once led into dining rooms. On my first snorkel, a small octopus watched me from inside a terracotta pipe the whole time I was there.</div>
      <div>It is one of the few places in the world where a history lesson and a wildlife encounter happen in the same breath.</div>
      <h2 id="how-to-see-it">How to see it</h2>
      {{snorkel}}
      <div>You do not need to be a diver:</div>
      <ul>
        <li><strong>Glass-bottom boats</strong> leave from the port of Baia and let you look down on the ruins while staying dry. Perfect for families with small children and anyone who prefers not to swim.</li>
        <li><strong>Snorkelling tours</strong> cover the shallow areas, where many of the floors and walls are just a few metres down. You need to be a confident swimmer, but no experience is necessary.</li>
        <li><strong>Guided dives</strong> take certified divers, and beginners on introductory programmes, to the deeper sites like the Nymphaeum of Claudius. All visits within the park are with authorised local operators.</li>
      </ul>
      {{castle}}
      <h2 id="a-full-day-in-the-campi-flegrei">A full day in the Campi Flegrei</h2>
      <div>My favourite way to do Baia is as a full day that starts above ground and ends below the water.</div>
      <div>Begin in the morning at the <strong>Archaeological Park of the Baths of Baia</strong>, a hillside of terraces, pools and vaulted halls, where you can still walk through the so-called Temple of Mercury, a great domed hall older than the Pantheon. Then drive up to the <strong>Aragonese castle</strong>, home of the Archaeological Museum of the Campi Flegrei, to see the original statues from the Nymphaeum and enjoy the view over the bay.</div>
      <div>After a seafood lunch by the harbour, spaghetti with clams, fried anchovies, a glass of local Falanghina, take to the water in the afternoon, when the sea is warm and the light comes down through the surface in long golden beams.</div>
      <div>If you have more time, add the <strong>Solfatara crater</strong> at Pozzuoli, the amphitheatre of Pozzuoli, or the legendary <strong>Cave of the Sibyl</strong> at Cuma, where Virgil’s hero Aeneas came to hear his future.</div>
      {{oculus}}
      <h2 id="why-it-stays-with-you">Why it stays with you</h2>
      <div>Most ruins tell you how people lived. Baia also tells you how the earth itself moves: slowly, patiently, and without asking permission. Swimming above a Roman mosaic floor, with fish where the guests once reclined, is a strange and quiet reminder that even the most glamorous places are only ever borrowed from the landscape.</div>
      <h2 id="tips-for-first-time-snorkellers">Tips for first-time snorkellers</h2>
      <div>Many of my clients have never snorkelled before Baia, and almost all of them love it. A few things help:</div>
      <ul>
        <li><strong>Practise in a pool or calm bay first</strong> if you are nervous. Breathing through a snorkel feels strange for the first few minutes.</li>
        <li><strong>Listen to the briefing.</strong> Guides explain where to swim, what you will see and how to protect the site.</li>
        <li><strong>Wear the wetsuit, even in summer.</strong> It keeps you warm, protects you from the sun and makes you float more easily.</li>
        <li><strong>Stay with the guide.</strong> They know where the best mosaics are, and they will point out the octopuses.</li>
        <li><strong>Do not stand or kick near the floors.</strong> Fins can damage mosaics in seconds.</li>
      </ul>
      <h2 id="where-to-eat-and-stay">Where to eat and stay</h2>
      <div>The Campi Flegrei are wonderful for food. Pozzuoli has one of the liveliest fish markets in the area, and the harbour restaurants of Baia and Bacoli serve the catch of the day with local wines from the volcanic soil, like <strong>Falanghina dei Campi Flegrei</strong> and the red <strong>Piedirosso</strong>. Lunch by the water, with a plate of fried anchovies and a glass of cold white, is part of the experience.</div>
      <div>You can easily visit Baia as a <a href="/naples-pompeii-amalfi-coast-tours">day trip from Naples</a>, which is about 40 minutes away by car or by the local train. But if you would like a quieter base, there are small hotels and B&amp;Bs around Bacoli and Pozzuoli, close to the sea and far from the city noise.</div>
      {{lunch}}
      <h2 id="planning-tips">Planning tips</h2>
      <ul>
        <li><strong>Best season:</strong> May to October, when the water is warm and the sea is usually calm. June and September are ideal.</li>
        <li><strong>Book ahead in summer.</strong> Snorkelling and diving groups are small and fill up.</li>
        <li><strong>Choose by comfort:</strong> glass-bottom boat if you prefer to stay dry, snorkelling if you can swim, diving for the deeper sites.</li>
        <li><strong>Visibility varies.</strong> Calm, sunny mornings are usually clearest. Operators may cancel in rough sea.</li>
        <li><strong>Bring reef-safe sunscreen, a towel and a dry bag.</strong> Wetsuits and masks are usually provided.</li>
        <li><strong>Look, don’t touch.</strong> It is a protected site. Nothing may be removed, and touching the mosaics damages them.</li>
        <li><strong>Combine land and sea.</strong> Do the baths and the castle museum in the morning, the water in the afternoon.</li>
      </ul>
      <div>If you find yourself near Naples, skip one more pizza queue and go and see it. <strong>Bring a mask.</strong></div>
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
      caption = %( caption="#{ERB::Util.h(image["caption"])}") if image["caption"]
      %(<action-text-attachment sgid="#{blob.attachable_sgid}" content-type="image/webp" ) +
        %(filename="#{ERB::Util.h(blob.filename.to_s)}"#{caption}></action-text-attachment>)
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
