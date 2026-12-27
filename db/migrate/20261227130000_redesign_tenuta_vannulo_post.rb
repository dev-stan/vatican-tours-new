# Rewrites "Tenuta Vannulo: In Search of Italy's Best Buffalo Mozzarella" (/blog/tenuta-vannulo-best-buffalo-mozzarella,
# moved from the newsletter by RetireNewsletterArticles) as the redesigned story: Pasquale Izzo's first-person visit, a
# guide to Italian mozzarella, the farm, its buffalo, how mozzarella is made, what to do at Vannulo with its opening
# hours, a day with the temples of Paestum, planning tips, FAQs and a call to action. Dated 18 December 2026. It also
# adds a related reading line to the end of the Baia post, which links back here.
#
# SEO notes applied: meta title and description, the hero alt, a table of contents linking 8 of the 9 h2s by stable
# ids, the four steps of how it's made as a <ul> with bold step names, the opening hours as a facts table dated
# December 2026, the DOP consortium, the European Commission and the farm's website as followed links (new tab,
# rel="noopener"), internal links to /naples-pompeii-amalfi-coast-tours, /plan-your-trip/ and the Baia post, and the
# planning questions as FAQs (FAQPage structured data comes with them). The old /newsletter/ address already 301s here
# (config/routes.rb). Still to check before go-live: that the pink farmhouse in the hero is at Vannulo (if not, use
# the dairy photo, newsletter/tenuta-vannulo-02-working-the-curd.webp); reuse rights for the photos, all from the
# original newsletter, especially the Tomb of the Diver (museum) and the Cilento coast; the opening hours each season.
#
# The photos are the newsletter story's WebP files, larger than the review copy's, plus the wide buffalo photo, new.
# The content is frozen here so later edits elsewhere can't change what this migration does. Skipped where the post
# doesn't exist in this database. Photos are paths under app/assets/images; in the body, {{name}} becomes an inline
# photo, uploaded as an Active Storage blob (its alt text in the blob's metadata) and embedded as an ActionText
# attachment with its caption, and {{a+b}} becomes a gallery of those photos side by side, captioned by the
# <div class="gallery-caption"> after it.
class RedesignTenutaVannuloPost < ActiveRecord::Migration[8.1]
  # Each save commits straight away, so the touches its after-commit callbacks make land before the timestamps below
  # are set, not after them.
  disable_ddl_transaction!

  # The model as it was when this migration was written.
  class Post < ActiveRecord::Base
    self.table_name = "blog_posts"
    def self.polymorphic_name = "BlogPost"

    has_rich_text :body
    has_one_attached :hero_image
  end

  IMAGE_DIR = "app/assets/images"
  SLUG = "tenuta-vannulo-best-buffalo-mozzarella"
  BAIA_SLUG = "baia-roman-resort-you-visit-in-a-wetsuit"
  BAIA_RELATED = %(<div><strong>Related reading:</strong> <a href="/blog/#{SLUG}">Tenuta Vannulo: In Search of Italy’s ) +
                 %(Best Buffalo Mozzarella</a>, a day at the organic buffalo farm and the Greek temples of Paestum.</div>)

  POST = YAML.safe_load(<<~'YAML')
    title: "Tenuta Vannulo: In Search of Italy’s Best Buffalo Mozzarella"
    published_at: 2026-12-18 00:00
    excerpt: There is mozzarella, and then there is mozzarella eaten an hour after it was made, on the farm where the buffalo live. A licensed Salerno guide on Tenuta Vannulo, near Paestum.
    meta_title: "Tenuta Vannulo: Buffalo Mozzarella Farm Visit Near Paestum"
    meta_description: "A licensed Salerno guide on Tenuta Vannulo, the organic farm near Paestum famous for Italy’s best buffalo mozzarella: history, tours and tips."
    region: Naples, Pompeii and Amalfi Coast
    topics: Food & wine, Farm visits
    author_name: Pasquale Izzo
    author_role: licensed tour guide in Salerno
    hero_image:
      file: newsletter/tenuta-vannulo-09-the-estate.webp
      alt: The pink farmhouse of Tenuta Vannulo, its front covered in bougainvillea, among trees and lawns on the estate near Paestum
      caption: There is mozzarella, and then there is mozzarella eaten an hour after it was made, on the farm where the buffalo live.
    images:
      buffalo:
        file: blog/tenuta-vannulo-buffalo-sele-plain.webp
        alt: Water buffalo grazing by a fence in front of prickly pear cactus and a tall row of cypress trees
        caption: Water buffalo on the plain of the river Sele, the heart of the Salerno mozzarella country.
      estate:
        file: newsletter/tenuta-vannulo-08-farmhouse-and-garden.webp
        alt: A white farm building under a large umbrella pine, with a vegetable garden in front, at Tenuta Vannulo
        caption: Gardens and farm buildings on the estate, a short drive from the temples.
      casari:
        file: newsletter/tenuta-vannulo-02-working-the-curd.webp
        alt: Cheesemakers in white caps and uniforms working fresh curd at steel tables in the Vannulo dairy
      hot_water:
        file: newsletter/tenuta-vannulo-03-shaping-by-hand.webp
        alt: Two cheesemakers in white working the curd by hand in a steel tank of hot water, in front of a window
      stretch:
        file: newsletter/tenuta-vannulo-05-stretching-the-curd.webp
        alt: Hands stretching glossy white mozzarella curd with a wooden paddle and a bowl
        caption: "Pasta filata: the curd is stretched until it turns smooth and glossy."
      cold_water:
        file: newsletter/tenuta-vannulo-04-into-cold-water.webp
        alt: Hands dropping freshly shaped balls of buffalo mozzarella into a tank of cold water
        caption: Fresh balls go into cold water the moment they are shaped.
      gelato:
        file: newsletter/tenuta-vannulo-06-buffalo-milk-gelato.webp
        alt: Scoops of buffalo-milk gelato, one white and one custard yellow, with a wafer, on a slice of bread
      museum:
        file: newsletter/tenuta-vannulo-07-farm-museum.webp
        alt: Old wooden spoons, paddles, brass bowls and dairy tools laid out on a table in the museum of rural life
      temple:
        file: newsletter/tenuta-vannulo-13-paestum-temple.webp
        alt: The Doric Temple of Hera II at Paestum under a blue sky, with an umbrella pine beside it
        caption: The Temple of Hera II, long known as the Temple of Neptune, built around 450 BC.
      colonnade:
        file: newsletter/tenuta-vannulo-11-paestum-colonnade.webp
        alt: A stone walkway between rows of weathered Doric columns inside a temple at Paestum
        caption: Walking among the Doric columns at Paestum.
      diver:
        file: newsletter/tenuta-vannulo-12-tomb-of-the-diver.webp
        alt: Ancient Greek fresco of a young man diving from a platform towards the water, from the Tomb of the Diver
        caption: The Tomb of the Diver, in the National Archaeological Museum of Paestum.
      cilento:
        file: newsletter/tenuta-vannulo-10-cilento-coast.webp
        alt: A deep blue bay below green, scrubby hills on the Cilento coast, with mountains across the water
        caption: The Cilento coast, south of Paestum.
    faqs:
      Do you need to book a tour at Vannulo?: "You can buy mozzarella and visit the yogurteria without booking, but guided tours of the stables and the dairy are arranged in advance by email (info@vannulo.it) or phone (+39 0828 727894), and in summer they fill up."
      What time does the mozzarella sell out?: Sales open at 9:30, and on a busy summer morning there is a queue before the doors open. By lunchtime the last balls are often gone, so arrive by 9:30, especially in summer and at weekends.
      How far is Vannulo from Naples and Salerno?: About 45 minutes by car from Salerno and an hour and a half from Naples or the Amalfi Coast. It is a ten-minute drive from the temples of Paestum.
      Is Vannulo mozzarella sold in shops?: No. Vannulo sells almost all of its mozzarella at the farm, so you will not find it in shops or at the airport. If you want it, you go to the farm.
    cta_heading: Let me plan your day at Paestum
    cta_text: "I can book your guided visit at Tenuta Vannulo, arrange a driver from Naples, Salerno or the Amalfi Coast, and build a full day around it, from a mozzarella breakfast at the farm to the temples and the Tomb of the Diver in the afternoon."
    cta_links:
      Help plan my trip →: /plan-your-trip/
      Check all our tours from Naples →: /naples-pompeii-amalfi-coast-tours
    newsletter_heading: Stay Close to Italy
    newsletter_text: A little inspiration from Italy, delivered monthly. Local stories, hidden corners and insider insights from the people who know Italy best.
    footnote: 'Opening hours: <a href="https://www.vannulo.it/">Tenuta Vannulo</a>, December 2026. DOP rules: <a href="https://ec.europa.eu/agriculture/eambrosia/geographical-indications-register/">European Commission</a>. Tours, hours and sales vary by season; always check with the farm before you go.'
    body: |
      <div>If you have only ever had mozzarella from a supermarket fridge, you have met a polite, slightly rubbery relative of the real thing. True buffalo mozzarella is glossy, tender and so fresh that when you cut it, milky whey runs across the plate. For many Italians, and plenty of food critics, the finest of it comes from one family farm on the plain below the Greek temples of <strong>Paestum</strong>: <strong>Tenuta Vannulo</strong>. I live less than an hour away, I have taken hundreds of guests there, and I still arrive early.</div>
      <div class="toc"><strong>In this post</strong><ol>
        <li><a href="#a-cheese-with-nowhere-to-hide">First bite</a></li>
        <li><a href="#a-quick-guide-to-italian-mozzarella">Mozzarella guide</a></li>
        <li><a href="#the-farm">The farm</a></li>
        <li><a href="#happy-buffalo-make-better-milk">The buffalo</a></li>
        <li><a href="#how-its-made">How it’s made</a></li>
        <li><a href="#what-to-do-at-vannulo">What to do</a></li>
        <li><a href="#vannulo-and-the-temples-of-paestum">Paestum</a></li>
        <li><a href="#planning-tips">Planning tips</a></li>
      </ol></div>
      <h2 id="a-cheese-with-nowhere-to-hide">A cheese with nowhere to hide</h2>
      <div>The first time I took a group of American guests to Vannulo, one of them, a retired chef from Chicago, cut into a warm ball of mozzarella at a wooden table outside the shop, tasted it, and put his fork down. He said nothing for a while. Then he asked me, quite seriously, whether we could come back the next morning.</div>
      <div>That is the effect this place has. Buffalo mozzarella is one of the simplest foods in the world: milk, salt, a little rennet, skill and time. There is no sauce, no aging, no cellar to hide behind. If the milk is ordinary, the cheese is ordinary. If the milk is exceptional and the cheese is made by hand within hours of milking, you get something that tastes faintly sweet, a little tangy, and of fresh grass.</div>
      <div>I am a licensed guide in the province of Salerno, and most of my working days are spent among temples, cathedrals and coastal villages. But when guests ask me for the single experience they will remember longest, I often send them to a buffalo farm.</div>
      {{buffalo}}
      <h2 id="a-quick-guide-to-italian-mozzarella">First, a quick guide to Italian mozzarella</h2>
      <div>Italy’s most prized mozzarella is <strong>Mozzarella di Bufala Campana DOP</strong>, made only from the rich milk of water buffalo. The name has been protected for decades. It was first recognised in Italy in 1993, and <a href="https://www.mozzarelladop.it/" target="_blank" rel="noopener">the producers’ consortium</a> secured the European protected designation of origin in 1996. The protected area covers the whole provinces of Caserta and Salerno, plus parts of Naples and Benevento, and a few areas in neighbouring regions such as Lazio, Puglia and Molise.</div>
      <div>The rules are strict. According to <a href="https://ec.europa.eu/agriculture/eambrosia/geographical-indications-register/" target="_blank" rel="noopener">the European Commission</a>, producers have no more than 60 hours between milking and the start of cheesemaking, which is one reason the very best mozzarella is made right next to the herd.</div>
      <div>How the buffalo reached southern Italy is still debated. The EU’s own summary says historical sources put them here by the 7th century; other theories credit the Goths or the Normans. Whatever the route, the animals thrived in the marshy coastal plains, and by the Middle Ages monks near Naples were already offering fresh buffalo cheese to pilgrims. The word “mozzarella” itself comes from <em>mozzare</em>, to cut off, after the way the cheesemaker pinches each ball from a long rope of stretched curd.</div>
      <div>Within the protected area there are two great schools, and Italians argue about them very happily:</div>
      <ul>
        <li><strong>Caserta</strong>, north of Naples, has the highest concentration of dairies and the oldest mozzarella traditions. Its mozzarella tends to be a little saltier and more assertive.</li>
        <li><strong>Salerno and Paestum</strong>, to the south, are known for a slightly milder, sweeter style. I am biased, of course. I live here.</li>
      </ul>
      <h3 id="a-few-tips-before-you-go-hunting">A few tips before you go hunting</h3>
      <ul>
        <li><strong>Freshness is everything.</strong> Mozzarella is at its best within a day or two of being made. Never refrigerate it if you are eating it that day; keep it in its liquid at room temperature.</li>
        <li><strong>Look for the DOP logo</strong> on the packaging if you are buying in a shop, so you know it is genuinely made with buffalo milk from the protected area.</li>
        <li><strong>Go to the source.</strong> The best experience is buying directly from a <em>caseificio</em> (dairy) in the morning, while the cheese is still warm.</li>
        <li><strong>Learn the shapes.</strong> A classic ball is a <em>tondo</em>; small bites are <em>bocconcini</em> or <em>ciliegine</em>; a braid is a <em>treccia</em>; and smoked mozzarella is labelled <em>affumicata</em>.</li>
      </ul>
      <div>And how do locals eat it? Simply. At room temperature, torn rather than sliced, with a few ripe tomatoes, a leaf of basil and a thread of good olive oil. Never melted on a pizza if it is truly fresh: that is a waste of the whey. Save the slightly older balls for cooking, and keep the freshest for the table.</div>
      <h2 id="the-farm">Tenuta Vannulo: the farm that wrote its own rules</h2>
      <div>Tenuta Vannulo sits in the countryside of Capaccio, a ten-minute drive from the temples of Paestum and about 100 kilometres south of Naples. The land has been farmed by the Palmieri family since 1907, when Antonio Palmieri’s grandfather took it on. For most of the 20th century it was a mixed farm of fruit, vegetables and livestock. It was Antonio who, from the late 1980s, turned it into a dairy, and today his children work alongside him.</div>
      <div>Vannulo was a pioneer of organic buffalo farming, the first organic producer of buffalo milk, and it remains certified organic. President Sergio Mattarella has named Antonio Palmieri a <em>Cavaliere del Lavoro</em>, one of Italy’s highest honours for business, for his work in the buffalo-milk sector.</div>
      <div>Two things set Vannulo apart.</div>
      <div><strong>It uses only buffalo milk, and only its own.</strong> Many producers buy milk in, and plenty of cheaper “mozzarella” in Italy blends in cow’s milk. Vannulo makes everything exclusively from the milk of its own herd, from fodder grown on the estate, and it sells almost all of it on site. You will not find it in shops or at the airport. If you want it, you go to the farm.</div>
      <div><strong>It sells out.</strong> Around 400 kilos of mozzarella are made each day, and on a busy summer morning there is a queue at the counter before the doors open. By lunchtime the last balls are often gone. Every time a guest tells me “we’ll stop by in the afternoon”, I gently suggest otherwise.</div>
      {{estate}}
      <h2 id="happy-buffalo-make-better-milk">Happy buffalo make better milk</h2>
      <div>Visitors expect a cheese shop. What surprises them is the stables. The Palmieri family’s philosophy is simple: take care of the animals, and they will take care of you. Antonio Palmieri likes to say that animals must be treated well to give stress-free milk, and the whole farm is built around that idea.</div>
      <ul>
        <li><strong>Space and freedom.</strong> The herd lives in a vast, open, airy barn of about 5,000 square metres, with room to roam, rest and wallow. There is none of the smell you might expect from a farm of this size.</li>
        <li><strong>Massages on demand.</strong> Big rotating brushes hang along the stalls, and the buffalo queue up to use them, leaning in for a back-scratch whenever they feel like it.</li>
        <li><strong>Milking by choice.</strong> The animals walk into an automated milking system when they are ready, rather than being herded in at fixed times.</li>
        <li><strong>Music in the stables.</strong> Classical music, and sometimes jazz, plays in the barn. My guests laugh, until they see how calm the animals are.</li>
        <li><strong>Close care.</strong> Each buffalo wears a microchip. If anything about her milk looks unusual, it is set aside and she goes to the vet.</li>
      </ul>
      <div>The herd numbers several hundred animals; figures of around 600 buffalo are quoted for the farm. A European Union Horizon 2020 project, Agrispin, chose Vannulo as an example of good Italian practice in organic farming and animal welfare.</div>
      <div>And the critics agree that it shows in the cheese. In a blind tasting by the Italian food guide Gambero Rosso, Vannulo’s mozzarella came out on top among the producers of the Salerno area. It has since been praised by everyone from Italian food writers to American television.</div>
      <h2 id="how-its-made">How buffalo mozzarella is made</h2>
      <div>If you join a guided tour, you will watch the cheesemakers, the <em>casari</em>, at work behind glass. It helps to know what you are looking at.</div>
      {{casari+hot_water}}
      <div class="gallery-caption">The casari at work in the dairy. Working the curd in hot water.</div>
      <ul>
        <li><strong>The milk.</strong> Fresh buffalo milk arrives straight from the stables, sometimes within minutes. It has roughly twice the fat of cow’s milk and more protein, which is where the richness comes from.</li>
        <li><strong>The curd.</strong> Natural whey starter and rennet are added, and the milk sets into a soft curd. This is cut and left to mature in its whey until it reaches just the right acidity.</li>
        <li><strong>The stretch.</strong> This is the magic part, the <em>filatura</em>. The curd is cut into pieces and worked in near-boiling water with wooden paddles, pulled and folded until it turns smooth, elastic and shiny. Mozzarella is a <em>pasta filata</em>, a “spun paste” cheese, like provolone and caciocavallo.</li>
        <li><strong>The cut.</strong> The cheesemakers shape the hot cheese and pinch off each ball by hand, the <em>mozzatura</em> that gives mozzarella its name. The balls drop into cold water to firm up, then into a light brine.</li>
      </ul>
      {{stretch}}
      <div>The whole thing happens fast, and by hand. Watching an experienced <em>casaro</em> shape a perfect ball in a few seconds, with water steaming around his forearms, is one of my favourite sights in Campania.</div>
      {{cold_water}}
      <h2 id="what-to-do-at-vannulo">What to do at Vannulo</h2>
      <div>A visit to Vannulo is much more than a cheese run. Plan for a couple of hours.</div>
      <ul>
        <li><strong>Taste the mozzarella</strong> in its classic round form or as a braided <em>treccia</em>, with fresh ricotta. There is a tasting area where you can eat it on the spot, which I strongly recommend.</li>
        <li><strong>Visit the yogurteria.</strong> Palmieri was among the first to make yogurt and gelato from buffalo milk, and they are now cult favourites in their own right. Try the puddings, the creams and a buffalo-milk cappuccino, which is almost too rich to finish.</li>
        <li><strong>Try the chocolate.</strong> The farm also makes buffalo-milk chocolate and pralines, plus bread from its own bakery.</li>
        <li><strong>Take a guided tour</strong> of the stables and the dairy, where you can watch the curd being stretched and shaped by hand.</li>
        <li><strong>See the museum of rural life</strong>, the <em>Museo della civiltà contadina</em>, with old dairy and farm tools from the early 1900s, and photographs of buffalo grazing among the temples of Paestum.</li>
        <li><strong>Browse the leather workshop</strong>, the <em>Bottega della pelle</em>, which turns buffalo hide into bags, belts and small goods, so that nothing goes to waste.</li>
      </ul>
      {{gelato+museum}}
      <div class="gallery-caption">Buffalo-milk gelato, a cult favourite. Old dairy tools in the museum of rural life.</div>
      <h3 id="opening-hours">Opening hours at a glance</h3>
      <table class="facts"><tbody>
        <tr><th scope="row">Dairy (caseificio)</th><td>8:00–19:30</td></tr>
        <tr><th scope="row">Mozzarella sales and pick-up</th><td>9:30–17:00</td></tr>
        <tr><th scope="row">Yogurteria</th><td>7:00–19:30</td></tr>
        <tr><th scope="row">Tasting area</th><td>12:00–16:00</td></tr>
        <tr><th scope="row">Museum and leather workshop</th><td>Mon–Sat 8:00–18:00, Sun 8:00–14:00</td></tr>
      </tbody></table>
      <div class="note">As listed on <a href="https://www.vannulo.it/" target="_blank" rel="noopener">the farm’s website</a> in December 2026. Times change with the season, and mozzarella often sells out before closing. Book guided tours in advance by email (<a href="mailto:info@vannulo.it">info@vannulo.it</a>) or phone (<a href="tel:+390828727894">+39 0828 727894</a>).</div>
      <h2 id="vannulo-and-the-temples-of-paestum">Make a day of it: Vannulo and the temples of Paestum</h2>
      <div>This is where Vannulo becomes truly special. Ten minutes down the road stand the temples of Paestum, the Greek city of Poseidonia founded in the 6th century BC and renamed by the Romans. Its three Doric temples are among the best-preserved Greek temples anywhere in the world, Greece included, and since 1998 the site has been part of a UNESCO World Heritage listing together with the Cilento National Park, Velia and the Certosa di Padula.</div>
      {{temple}}
      <div>The grandest is the <strong>Temple of Hera II</strong>, built around 450 BC. For two centuries it was called the Temple of Neptune, a misreading by 18th-century scholars that has stuck, and you will still see both names on signs. Next to it stands the older <strong>Temple of Hera I</strong>, nicknamed the “Basilica”, and across the ancient city the <strong>Temple of Athena</strong>. I always tell my guests to walk right inside the colonnades: standing among those columns, built more than 2,400 years ago, never stops being astonishing.</div>
      {{colonnade}}
      <div>Leave time for the <strong>National Archaeological Museum of Paestum</strong>, across the road. Its treasure is the <strong>Tomb of the Diver</strong>, painted around 480–470 BC and discovered in 1968: a young man diving gracefully into water, probably an image of the passage from life to death. It is one of the very few Greek figurative paintings to have survived from that period, and it is far more moving in person than in any book.</div>
      {{diver}}
      <h3 id="how-i-plan-the-day">How I plan the day</h3>
      <div>Start at the farm in the morning, when the tours run and the mozzarella is at its freshest. Stay for a mozzarella lunch with a glass of chilled local white wine such as Fiano or Falanghina. Then spend the afternoon among the temples and in the museum, as the light softens and turns the stone gold. It is hard to think of <a href="/plan-your-trip/">a better day in southern Italy</a>.</div>
      <div>If you have an extra day, continue south along the Cilento coast: the fishing villages of Agropoli, Castellabate and Acciaroli, quiet beaches, and the ruins of Greek Velia. It is the part of Campania where Italians themselves go on holiday, and it is wonderfully free of crowds compared with the Amalfi Coast.</div>
      {{cilento}}
      <h2 id="planning-tips">Planning tips</h2>
      <ul>
        <li><strong>Go early.</strong> Arrive by 9:30, when sales open, especially in summer and at weekends. By lunchtime the mozzarella may be gone.</li>
        <li><strong>Book the tour ahead.</strong> Guided visits are arranged by email or phone, and in summer they fill up.</li>
        <li><strong>Getting there.</strong> Vannulo is about 45 minutes by car from Salerno and an hour and a half from <a href="/naples-pompeii-amalfi-coast-tours">Naples or the Amalfi Coast</a>. Paestum has its own railway station on the line south from Salerno, but the farm is best reached by car or with a driver.</li>
        <li><strong>Eat it there.</strong> Buffalo mozzarella travels badly. Eat it the same day if you can, and don’t put it in the fridge.</li>
        <li><strong>Taking some home?</strong> Ask for it packed in its liquid. It will keep for a day or two in a cool bag, but it does not survive a long flight well.</li>
        <li><strong>Combine it with the temples.</strong> Farm in the morning, Paestum in the afternoon. Late-afternoon light on the temples is unforgettable.</li>
        <li><strong>Best season.</strong> All year round. Spring and autumn are ideal for the temples; summer is busiest at the farm.</li>
      </ul>
      <h2 id="why-its-worth-the-trip">Why it’s worth the trip</h2>
      <div>The best food is often the simplest, and buffalo mozzarella has nowhere to hide: it is milk, salt, skill and time. At Vannulo you taste all four at their best, a short walk from the animals that made it possible. Once you have tried it there, the supermarket version will never quite feel the same.</div>
      <div>If you are anywhere near <a href="/naples-pompeii-amalfi-coast-tours">Naples, Salerno or the Amalfi Coast</a>, make the detour. <strong>Bring an appetite, and arrive early.</strong></div>
      <div><strong>Related reading:</strong> <a href="/blog/baia-roman-resort-you-visit-in-a-wetsuit">Baia: The Roman Resort You Visit in a Wetsuit</a>, snorkelling over Roman mosaics west of Naples.</div>
  YAML

  FIELDS = %w[title excerpt meta_title meta_description region topics author_name author_role faqs
              cta_heading cta_text cta_links newsletter_heading newsletter_text footnote].freeze

  def up
    post = Post.find_by(slug: SLUG)
    return say("#{SLUG}: not found, skipped") unless post

    published_at = Time.zone.parse(POST["published_at"].to_s)
    post.update!(**POST.slice(*FIELDS).symbolize_keys, published_at:,
                 hero_image_alt: POST.dig("hero_image", "alt"), hero_image_caption: POST.dig("hero_image", "caption"),
                 body: body_with_images)
    post.hero_image.attach(analyzed_blob(POST["hero_image"]))
    # Stamped with its new publication date, so the byline shows that date rather than "Updated" today.
    post.update_columns(updated_at: published_at)
    say "#{post.title}: redesigned"

    link_from_baia_post
  end

  def down
    raise ActiveRecord::IrreversibleMigration, "the post's earlier story isn't kept; restore it from a backup"
  end

  private

  # A small addition, not a revision: the Baia post keeps its date rather than showing "Updated" today.
  def link_from_baia_post
    baia = Post.find_by(slug: BAIA_SLUG) or return say("#{BAIA_SLUG}: not found, no related reading added")
    html = baia.body.body.to_html
    return if html.include?("/blog/#{SLUG}")

    updated_at = baia.updated_at
    baia.update!(body: "#{html}\n#{BAIA_RELATED}")
    baia.update_columns(updated_at:)
    say "#{BAIA_SLUG}: related reading added"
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
