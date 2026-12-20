# Moves "Gardens Fit for Popes and Cardinals" from the newsletter (/newsletter/gardens-fit-for-popes-and-cardinals) to
# the blog under a new address, /blog/papal-gardens-day-trips-from-rome, filed under Rome, with the redesigned story:
# Marco Simone's first-person guide to the Vatican Gardens, Castel Gandolfo, Villa d'Este and Villa Lante, why the
# princes of the Church built gardens, how to choose between them, planning tips, twelve photos and a call to action.
# Tour pages that listed the newsletter article under "Further reading" list the blog post instead, and the newsletter
# article is then deleted; its old address 301s to the blog post (config/routes.rb).
#
# SEO notes applied: meta title and description, a descriptive hero alt, an id on every section heading, internal
# links to /day-trips-from-rome, /vatican-tours, /contact and /plan-your-trip/, and the UNESCO listing as an external
# link in a new tab. The copy is the editor's record copy, unchanged. Image rights still to confirm before go-live: the
# Fountain of the Galleon (probably Wikimedia Commons, whose licence usually asks for a photographer credit) and
# Domitian's vaulted passage (from Romewise: permission and credit needed). The engraving, the Barberini Gardens, the
# Avenue of the Hundred Fountains and the water chain are small originals (about 500 px wide); swap in larger scans
# when we have them.
#
# The content is frozen here so later edits elsewhere can't change what this migration does. If the blog post already
# exists it is left alone. Photos are paths under app/assets/images; in the body, {{name}} becomes an inline photo,
# uploaded as an Active Storage blob (its alt text in the blob's metadata) and embedded as an ActionText attachment.
class MovePapalGardensToBlog < ActiveRecord::Migration[8.1]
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
  OLD_SLUG = "gardens-fit-for-popes-and-cardinals"

  POST = YAML.safe_load(<<~'YAML')
    slug: papal-gardens-day-trips-from-rome
    title: "Gardens fit for popes and cardinals: four green escapes from Rome"
    published_at: 2026-12-17 00:00
    excerpt: "Rome's holiest corners aren't all indoors. A licensed Rome guide picks four gardens built for popes and cardinals: the Vatican Gardens, Castel Gandolfo, Villa d'Este and Villa Lante."
    meta_title: "Papal Gardens Near Rome: 4 Day Trips | Vatican Tours Inc"
    meta_description: "A licensed Rome guide picks four gardens built for popes and cardinals: the Vatican Gardens, Castel Gandolfo, Villa d'Este and Villa Lante."
    region: Rome
    topics: Day trips, Gardens
    author_name: Marco Simone
    author_role: licensed guide in Rome
    hero_image:
      file: blog/villa-deste-fountain-of-neptune-tivoli.webp
      alt: The Fountain of Neptune and the Fountain of the Organ at Villa d'Este, Tivoli
      caption: The Fountain of Neptune below the Fountain of the Organ at Villa d'Este, Tivoli.
    images:
      engraving:
        file: blog/villa-deste-engraving-bird-eye-view.webp
        alt: Hand-coloured 17th-century bird's-eye engraving of Villa d'Este and its terraced gardens at Tivoli
        caption: "A cardinal's statement in green: an early bird's-eye view of Villa d'Este and its gardens."
      vatican:
        file: blog/vatican-gardens-aerial-view.webp
        alt: Formal gardens with clipped hedges and palms behind St. Peter's Basilica in the Vatican Gardens
        caption: The Vatican Gardens, with the dome of St. Peter's never far from view.
      galleon:
        file: blog/vatican-gardens-fountain-of-the-galleon.webp
        alt: Bronze model galleon spraying water from its cannons in the Fountain of the Galleon, Vatican Gardens
        caption: The Fountain of the Galleon, Paul V's little ship that fires water from its cannons.
      palace:
        file: blog/castel-gandolfo-papal-palace-lake-albano.webp
        alt: The papal palace of Castel Gandolfo on the rim above Lake Albano
        caption: The papal palace of Castel Gandolfo, high above Lake Albano.
      barberini:
        file: blog/castel-gandolfo-barberini-gardens.webp
        alt: Lily pond, clipped hedges and umbrella pines in the Barberini Gardens at Castel Gandolfo
        caption: "The Barberini Gardens: clipped hedges, umbrella pines and a lily pond."
      domitian:
        file: blog/castel-gandolfo-domitian-vaulted-passage.webp
        alt: Long vaulted Roman passage from the Villa of Domitian at Castel Gandolfo
        caption: Domitian's vaulted passage, part of the emperor's villa inside the papal estate.
      organ:
        file: blog/villa-deste-fountain-of-the-organ.webp
        alt: The ornate Fountain of the Organ with statues and cypress trees at Villa d'Este, Tivoli
        caption: The Fountain of the Organ, which still plays music powered only by water.
      hundred:
        file: blog/villa-deste-avenue-hundred-fountains.webp
        alt: Moss-covered tiers of small fountains along the Avenue of the Hundred Fountains at Villa d'Este
        caption: The Avenue of the Hundred Fountains, softened by centuries of moss and ferns.
      parterre:
        file: blog/villa-lante-parterre-fountain-of-the-moors.webp
        alt: The geometric parterre and Fountain of the Moors at Villa Lante, Bagnaia
        caption: The geometric parterre and the Fountain of the Moors at Villa Lante.
      chain:
        file: blog/villa-lante-water-chain.webp
        alt: Stone water chain with crayfish-shaped scrolls running between hedges at Villa Lante
        caption: "The water chain: look closely and you'll see the crayfish of Cardinal Gambara."
      table:
        file: blog/villa-lante-cardinals-table.webp
        alt: The long stone Cardinal's Table with a water channel down its centre at Villa Lante
        caption: The Cardinal's Table, where wine was chilled in the running water.
    cta_heading: Let us take you to the gardens
    cta_text: Want to see these gardens with someone who knows their stories? We can book your Vatican Gardens tour, arrange a driver to Tivoli, Castel Gandolfo or Bagnaia, and build a day around lunch, wine and the sights nearby, with a licensed guide by your side.
    cta_links:
      Check all our day trips from Rome →: /day-trips-from-rome
      Help plan my trip →: /plan-your-trip/
    newsletter_heading: Stay Close to Italy
    newsletter_text: "Once a month, our guides share what they're seeing: hidden corners, quieter times to visit and stories you won't find in guidebooks."
    footnote: Opening days, tour formats and access to the papal gardens change through the year. Check with us for the latest details when you plan your trip.
    body: |
      <div>Rome's holiest corners aren't all indoors. Some of them have fountains, holm oaks and a view of the dome. For centuries, popes and cardinals escaped the heat, noise and politics of the city for gardens built to impress God, rivals and visiting kings in roughly equal measure. Today you can walk where they did.</div>
      <div>I have been guiding in Rome for years, and when guests tell me they feel "churched out" after a few days of basilicas and frescoes, these are the places I send them. They are still about faith, power and art, but the story is told with water, stone and greenery instead of marble chapels. One is inside the Vatican walls. The other three make easy, rewarding <a href="/day-trips-from-rome">day trips from Rome</a>, and each has a very different personality.</div>
      <div>Here are my four favourites, what to look for when you get there, and how to choose between them.</div>
      <h2 id="why-the-princes-of-the-church-built-gardens">Why the princes of the Church built gardens</h2>
      <div>Renaissance Rome was a hot, crowded and often unhealthy city. Summers brought fevers, and anyone who could afford to leave did. For a pope or a cardinal, though, a garden was never just a place to cool off. It was a statement. Cardinals were princes in all but name, many of them from powerful families, and they competed with one another through art, buildings and hospitality. A spectacular garden showed off your wealth, your taste and your classical learning, and it was the perfect stage for entertaining the people whose votes you might one day need in a conclave.</div>
      {{engraving}}
      <div>That is why these gardens are full of hidden meanings. Fountains carry family emblems, statues tell stories from mythology, and the paths are designed to lead you through a sequence of surprises. Once you learn to read them, they become as rich as any frescoed chapel.</div>
      <h2 id="vatican-gardens">1. The Vatican Gardens: the Pope's own backyard</h2>
      <div>Most visitors to the Vatican never realise that more than half of the world's smallest state is green. Behind St. Peter's Basilica, on the slopes of the Vatican Hill, around 23 hectares of gardens fill the space inside the old walls: formal Italian parterres, English-style lawns, a small forest, grottoes, fountains and shaded avenues, with Michelangelo's dome always somewhere above the trees.</div>
      <div>Popes have used this hillside as a retreat since the Middle Ages. When Nicholas III moved the papal residence to the Vatican in the late 13th century, he planted an orchard and enclosed it with walls. Renaissance popes added pavilions and fountains, and later popes added the eccentric details that make a walk here so enjoyable.</div>
      {{vatican}}
      <div>A few things I always point out to my guests:</div>
      <ul>
        <li><strong>The Casina of Pius IV.</strong> A jewel of a summer house from the 1550s and 1560s, covered in stucco reliefs and mosaics. It was designed by Pirro Ligorio, the same architect behind Villa d'Este in Tivoli, so keep his name in mind. Today it is home to the Pontifical Academy of Sciences.</li>
        <li><strong>The fountains of Paul V.</strong> In the early 1600s the Borghese pope brought fresh water into the Vatican and celebrated with theatrical fountains. Look for the Fountain of the Eagle, with the Borghese dragon and eagle, and the Fountain of the Galleon, a little ship that fires water from its cannons.</li>
        <li><strong>The Lourdes Grotto.</strong> A faithful replica of the grotto at Lourdes, given to Leo XIII by French Catholics in 1902. It is a quiet place where you will often see people stop to pray.</li>
        <li><strong>The railway station.</strong> Yes, the Vatican has its own. It was built after the 1929 Lateran Treaty created the modern state, along with the Governorate Palace, which you'll also pass on your walk.</li>
      </ul>
      {{galleon}}
      <div><strong>Good to know:</strong> you can only see the gardens on a <a href="/vatican-tours">guided walking tour</a> or an open minibus tour, and places sell out, so book early. Your ticket also gets you into the <a href="/vatican-tours">Vatican Museums and the Sistine Chapel</a> the same day, which makes this the easiest garden on the list to fit into a busy Rome itinerary. Wear comfortable shoes: the hill is steeper than it looks.</div>
      <h2 id="castel-gandolfo">2. Castel Gandolfo: the papal summer retreat</h2>
      <div>High in the Alban Hills, about 25 km southeast of Rome, the town of Castel Gandolfo sits on the rim of an ancient volcano. Below it lies Lake Albano, a deep blue crater lake, and on the ridge above it sits the papal country estate. For almost four centuries, popes came here to escape Rome's summer heat.</div>
      {{palace}}
      <div>The estate covers around 135 acres, which makes it larger than Vatican City itself. The papal palace was built in the 1620s for Pope Urban VIII Barberini, and his family left its mark on the grounds too. The highlight for garden lovers is the Barberini Gardens, laid out in the 1600s on the land of the villa of Taddeo Barberini, the pope's nephew.</div>
      {{barberini}}
      <div>Walking through them feels like stepping between eras. There are clipped hedges and formal Italian parterres, long avenues of holm oaks, olive groves and terraces with sweeping views over the lake. Then, suddenly, you find yourself among Roman ruins. Long before any pope arrived, the Emperor Domitian built a vast villa on this same ridge in the first century AD, and parts of it, including a long vaulted passage and the remains of a small theatre, are now part of the estate. There is even a working farm, which supplied the papal table.</div>
      {{domitian}}
      <div>The papal tradition here is alive again. Pope Francis rarely used the palace and opened much of it to visitors, but Pope Leo XIV has brought back papal summer stays in Castel Gandolfo, and the town is enjoying the attention.</div>
      <div>After your visit, stay for lunch. The little piazza, with a fountain and a church by Bernini, is lined with cafés, and the restaurants on the lake road serve local wine from the Castelli Romani and dishes like porchetta from nearby Ariccia. In summer you can walk down to the lakeshore for a swim or a paddle.</div>
      <div><strong>Good to know:</strong> an easy half-day trip by regional train from Roma Termini or by car. Garden visits can change when the pope is in residence, so <a href="/contact">check with us</a> and we'll tell you what's open on your dates.</div>
      <h2 id="villa-deste-tivoli">3. Villa d'Este, Tivoli: a cardinal's water wonderland</h2>
      <div>If you only have time for one garden outside Rome, many people will tell you to make it this one, and I'd find it hard to disagree. Villa d'Este is a garden that wants to astonish you, and it still does.</div>
      <div>It was built by Cardinal Ippolito II d'Este, a man with an extraordinary pedigree. He was the son of Lucrezia Borgia and the grandson of Pope Alexander VI, and he hoped to become pope himself. When he was made governor of Tivoli in 1550, he found himself living in a former Benedictine monastery. He set out to turn it into something no visitor would forget, with Pirro Ligorio, our architect from the Vatican Gardens, as his designer.</div>
      <div>The result is a steep hillside of terraces, stairways and hundreds of fountains, pools, jets and cascades. The most remarkable thing is that none of it uses pumps. The water is channelled from the Aniene river and flows downhill by gravity alone, just as it did in the 16th century. The sound is everywhere: a constant rush and murmur that follows you through the gardens.</div>
      {{organ}}
      <div>Don't miss:</div>
      <ul>
        <li><strong>The Avenue of the Hundred Fountains.</strong> A long terrace lined with three tiers of small fountains, now softened with moss and ferns. It is one of the most photographed paths in Italy.</li>
        <li><strong>The Fountain of the Organ.</strong> A water-powered organ that still plays music, a technical marvel in its day. Check the times when it plays, and be there a few minutes early.</li>
        <li><strong>The Fountain of Neptune.</strong> The great cascade below the organ, with long pools in front of it. Stand at the end of the fish ponds for the classic view up the hill.</li>
        <li><strong>The Rometta.</strong> A miniature Rome in stone, with a little Tiber island, built so the cardinal could have the city he ruled over in his own garden.</li>
        <li><strong>The Fountain of the Owl.</strong> Originally, water forced through pipes made bronze birds sing until an owl appeared and silenced them.</li>
      </ul>
      {{hundred}}
      <div>Villa d'Este is a <a href="https://whc.unesco.org/en/list/1025" target="_blank" rel="noopener">UNESCO World Heritage Site</a> and became the model for Renaissance and Baroque gardens all over Europe. Composer Franz Liszt spent long stays here in the 19th century and wrote a piano piece inspired by its fountains. Inside the villa itself, the rooms are covered with frescoes, and the views from the upper loggia over the Roman countryside are worth the climb.</div>
      <div><strong>Good to know:</strong> Tivoli is about 30 km east of Rome. Combine Villa d'Este with Hadrian's Villa, the vast retreat of a Roman emperor just below the town and a UNESCO site of its own, for a full day. Morning light is best for the fountains, and the gardens are at their greenest from spring to early autumn.</div>
      <h2 id="villa-lante-bagnaia">4. Villa Lante, Bagnaia: the hidden jewel</h2>
      <div>Many garden historians call this the most perfect garden in Italy, yet few visitors to Rome ever find it. Villa Lante sits at the edge of the village of Bagnaia, just outside Viterbo, about an hour north of Rome by car. If Villa d'Este is a grand opera, Villa Lante is chamber music: smaller, quieter and perfectly composed.</div>
      {{parterre}}
      <div>Cardinal Gianfrancesco Gambara, Bishop of Viterbo, started the garden in 1566, with a design attributed to Vignola. Cardinal Alessandro Montalto, grand-nephew of Pope Sixtus V, finished it. Rather than one great palace, the villa has two small matching pavilions, one for each cardinal, so the garden, not the house, is the star.</div>
      <div>The genius of Villa Lante is that water tells a story as you walk downhill, from wild nature to human order:</div>
      <ul>
        <li><strong>The Fountain of the Deluge.</strong> At the top, water bursts from a rustic grotto, a reminder of the great flood.</li>
        <li><strong>The water chain.</strong> It then runs down a stone channel shaped like the limbs of a crayfish. That's a pun: <em>gambero</em> is Italian for crayfish, and the creature was Cardinal Gambara's emblem.</li>
        <li><strong>The Fountain of the Giants.</strong> Two reclining river gods, the Tiber and the Arno, preside over a cascade.</li>
        <li><strong>The Cardinal's Table.</strong> A long stone table with a channel of running water down its middle, where wine was chilled for outdoor dinners. It's my guests' favourite detail every time.</li>
        <li><strong>The Fountain of the Moors.</strong> Finally, the water arrives in a square, geometric parterre, where four bronze youths hold up the star and mountains of Cardinal Montalto's coat of arms.</li>
      </ul>
      {{chain}}
      <div>There's a well-known story that Pope Gregory XIII, on a visit, saw how much the villa had cost and cut the cardinal's allowance. Whether or not it's true, once you've seen the garden, you'll understand why it's told.</div>
      {{table}}
      <div>Make a day of it. Viterbo, just down the road, was the papal seat for part of the 13th century, and its Palazzo dei Papi saw the longest papal election in history. The cardinals took nearly three years to choose a pope, until the exasperated locals locked them in, put them on bread and water and, so the story goes, took the roof off. Nearby Caprarola has the magnificent Palazzo Farnese, another cardinal's palace with its own gardens.</div>
      <div><strong>Good to know:</strong> about an hour north of Rome near Viterbo. It's quiet and uncrowded, ideal if you'd rather skip the tour buses. Public transport is possible but slow, so a car or a private driver makes this trip far easier.</div>
      <h2 id="which-one-is-for-you">Which one is for you?</h2>
      <ul>
        <li><strong>Short on time?</strong> The Vatican Gardens, right in the city, and combined with the Museums and Sistine Chapel.</li>
        <li><strong>Want views and a slower pace?</strong> Castel Gandolfo, with lunch by the lake.</li>
        <li><strong>Want to be amazed?</strong> Villa d'Este's fountains, ideally with Hadrian's Villa.</li>
        <li><strong>A true garden lover?</strong> Villa Lante, with Viterbo or Caprarola.</li>
      </ul>
      <h2 id="planning-tips">Planning tips from a Rome guide</h2>
      <ul>
        <li><strong>Go in spring or early autumn.</strong> April to June and September to October bring flowers, comfortable temperatures and full fountains. August can be very hot on these hillsides.</li>
        <li><strong>Start early.</strong> Gardens are at their best in the morning light, before the heat and the groups.</li>
        <li><strong>Check opening days with us.</strong> Hours change with the seasons, and papal gardens can close for events or when the pope is in residence. We keep track, so just ask.</li>
        <li><strong>Wear good shoes.</strong> Every garden on this list is built on a slope, with gravel paths, steps and uneven stone.</li>
        <li><strong>Don't try to do them all at once.</strong> Each garden outside Rome deserves its own day, with time for lunch and a wander through the town.</li>
        <li><strong><a href="/plan-your-trip/">Consider a guide.</a></strong> These gardens are full of symbols, family emblems and stories that are easy to walk past. Knowing who built them, and why, changes what you see.</li>
      </ul>
      <div>When you're back in Rome after a day among the fountains, the city looks different. You start noticing the same family crests on palaces and churches, the same names on fountains and obelisks. The popes and cardinals who built these gardens also built much of the Rome you see today. Their gardens were where they went to breathe.</div>
  YAML

  FIELDS = %w[slug title excerpt meta_title meta_description region topics author_name author_role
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

    retire_newsletter_article(post)
  end

  def down
    raise ActiveRecord::IrreversibleMigration, "the newsletter article was deleted; restore it from a backup"
  end

  private

  # Hands the newsletter article's tour-page links and booking buttons to the blog post, then deletes it.
  def retire_newsletter_article(post)
    article = Article.find_by(slug: OLD_SLUG) or return say("#{OLD_SLUG}: no newsletter article to remove")

    moved = PlanningArticle.where(article_type: "NewsletterArticle", article_id: article.id)
                           .update_all(article_type: "BlogPost", article_id: post.id, updated_at: Time.current)
    PromotedTour.where(post_type: "NewsletterArticle", post_id: article.id)
                .update_all(post_type: "BlogPost", post_id: post.id, updated_at: Time.current)
    article.destroy!
    say "#{OLD_SLUG}: newsletter article removed, #{moved} tour page links now point to the blog post"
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
