# Moves "Eremito: a Vacation for the Soul in Umbria" from the newsletter to the blog, rewritten as Peter's first-person
# visit and filed under Umbria. The newsletter article is unpublished (the route /newsletter/eremito-vacation-for-the-
# soul-umbria now 301s to /blog/eremito-vacation-for-the-soul-umbria), which also takes it off the newsletter list and
# the sitemap, and the tour pages that listed it under "Further reading" now list the blog post instead. The content is
# frozen here so later edits elsewhere can't change what this migration does. If the blog post already exists it is
# left alone. New photos live in app/assets/images/blog; the hotel's original six stay in app/assets/images/newsletter,
# where the newsletter migration still reads them. In the body, a line {{name}} becomes an inline photo, uploaded as an
# Active Storage blob (its alt text in the blob's metadata) and embedded as an ActionText attachment with its caption.
#
# Facts still to confirm with the editor before go-live: the rate, tourist tax and retreat dates on eremito.com, and
# "Open: most of the year", which BBC Travel contradicts ("open year-round"). The Orvieto and Civita photos aren't the
# hotel's: their credit belongs in the footnote once the usage rights are confirmed.
class MoveEremitoToBlog < ActiveRecord::Migration[8.1]
  # The models as they were when this migration was written.
  class Post < ActiveRecord::Base
    self.table_name = "blog_posts"
    def self.polymorphic_name = "BlogPost"

    has_rich_text :body
    has_one_attached :hero_image
  end

  class NewsletterArticle < ActiveRecord::Base
    self.table_name = "newsletter_articles"
  end

  class PlanningArticle < ActiveRecord::Base
    self.table_name = "planning_articles"
  end

  IMAGE_DIR = "app/assets/images"
  BBC_URL = "https://www.bbc.com/travel/article/20261126-the-italian-hotel-where-guests-live-like-monks"

  POST = YAML.safe_load(<<~YAML)
    slug: eremito-vacation-for-the-soul-umbria
    title: "Eremito: a Vacation for the Soul in Umbria"
    published_at: 2026-12-20 00:00
    author_name: Peter Zalewski
    author_role: CEO, Vatican Tours Inc
    inspired_by: 'This post was inspired by <a href="#{BBC_URL}">an article published by BBC Travel</a>.'
    excerpt: No wi-fi, no TV and dinner eaten in total silence. A night at Eremito, a hotel built on a 14th-century hermitage in the woods of southern Umbria, and why offline is the new luxury.
    meta_title: "Eremito, Umbria: Silent Hermitage Hotel | Vatican Tours Inc"
    meta_description: "Silent candle-lit dinners, stone cells and no wi-fi: what a stay at Eremito, Umbria’s hermitage hotel, is really like, with rates, tips and directions."
    region: Umbria
    topics: Hotels, Slow travel
    hero_image:
      file: blog/eremito-00-entrance-night.webp
      alt: The entrance to Eremito by night. The hotel rises from the stone remains of a 14th-century hermitage.
      caption: The entrance to Eremito by night. The hotel rises from the stone remains of a 14th-century hermitage.
    images:
      refectory:
        file: newsletter/eremito-02-refectory.webp
        alt: The refectory at Eremito, a vaulted stone hall with long wooden tables laid along the walls and a fire at the far end.
        caption: The refectory, where dinner is eaten in silence.
      relax:
        file: blog/eremito-08-relax-area.webp
        alt: The vaulted relaxation area, with kilim cushions and a daybed for reading or simply sitting still.
        caption: The vaulted relaxation area, with kilim cushions and a daybed for reading or simply sitting still.
      lounge:
        file: newsletter/eremito-03-stone-lounge.webp
        alt: A candle-lit stone lounge carved into the rock, with kilim cushions on the floor.
        caption: Kilim cushions and candlelight in one of the stone lounges.
      forest:
        file: newsletter/eremito-04-monte-peglia-forest.webp
        alt: Eremito seen from afar, a small stone building in the middle of the dense forests of Monte Peglia.
        caption: The hotel sits within the forests of the Monte Peglia UNESCO Biosphere Reserve.
      corridor:
        file: newsletter/eremito-05-candlelit-corridor.webp
        alt: A long vaulted stone corridor lit by candles in wall niches.
        caption: Candle-lit corridors lead to the celluzze.
      yoga:
        file: newsletter/eremito-06-yoga-studio.webp
        alt: The yoga studio, with mats and cushions on a wooden floor and a large window onto the mountains.
        caption: Mountain views from the yoga studio.
      valley:
        file: blog/eremito-09-monte-peglia-valley.webp
        alt: Wooded valleys on the slopes of Monte Peglia, all part of the protected biosphere reserve.
        caption: Wooded valleys on the slopes of Monte Peglia, all part of the protected biosphere reserve.
      orvieto:
        file: blog/orvieto-cliff-cathedral.webp
        alt: Orvieto and its cathedral, high on a cliff of volcanic rock.
        caption: Orvieto and its cathedral, high on a cliff of volcanic rock.
      civita:
        file: blog/civita-di-bagnoregio-mist.webp
        alt: Civita di Bagnoregio and its long footbridge, rising out of the morning mist.
        caption: Civita di Bagnoregio and its long footbridge, rising out of the morning mist.
    cta_heading: Let us plan your stay at Eremito
    cta_text: Ready to switch off completely? I can book your room or a retreat, arrange your transfer from Rome or Fabro Ficulle station, and add a few days in Orvieto, Assisi or the hill towns of Umbria before or after.
    cta_links:
      Help plan my trip →: /plan-your-trip/
      Check all our Umbria Tours →: /umbria-tours
    newsletter_heading: Stay close to Italy
    newsletter_text: Join our newsletter for new stories, quieter visiting times and travel ideas. Once a month, no spam.
    footnote: 'Background from Vittoria Traverso, <a href="#{BBC_URL}">“It’s like a vacation for the soul”: The Italian hotel where guests live like monks</a>, BBC Travel, November 2026, and the <a href="https://www.eremito.com/en/">Eremito official website</a>. Rates and retreat dates as listed on 30 November 2026; please confirm before booking. Eremito photos courtesy of Eremito.'
    body: |
      <div>The gong sounded once, deep and slow, and the conversation in the courtyard simply stopped. We filed into a vaulted stone hall lit only by candles, took our places on the same side of a long wooden table, and for the next hour nobody said a word. <strong>It was one of the strangest, and most beautiful, dinners of my life.</strong></div>
      <h2>No wi-fi, no TV, no talking at dinner</h2>
      <div>I had been warned. No wi-fi, no television, and on most of the property, no phone signal. A single bed in a cell of about nine square metres. Dinner eaten in total silence. When I told friends where I was going, most of them laughed. One asked, quite seriously, what I had done wrong.</div>
      <div>Still, a growing number of people are seeking out exactly this kind of stay. Tucked into the woods of southern Umbria, on the remains of a hermitage dating back to the 1300s, Eremito now comes up again and again whenever people talk about unusual places to sleep in Italy. A recent BBC Travel feature visited the hotel and quoted one of its yoga teachers, who called it “like a vacation for the soul.” The phrase stuck with me.</div>
      <div>I wanted to understand why. So I went.</div>
      <h2>Dinner in silence</h2>
      {{refectory}}
      {{relax}}
      <div>Evenings here never change. As dusk falls, everyone waits by the refectory door until the gong is struck, and from then until the last plate is cleared, the room stays wordless.</div>
      <div>Candles are the only light under the stone vaults. Like the monks before them, diners take seats on a single side of the long tables, so each person looks at the wall and the flickering candles rather than at a neighbour. Somewhere in the background, Gregorian chant plays at barely a whisper. The meal runs to four vegetarian courses built on whatever the season and the garden offer: vegetables, pulses, grains, local cheese, bread and fresh herbs. A typical autumn menu might open with a salad of endive, walnuts and pecorino and move on to a soup of squash and chestnuts with thyme.</div>
      <div>The first ten minutes were awkward. In a silent room, bread is loud and every clink of a glass carries. Sitting shoulder to shoulder with someone you cannot speak to is oddly intimate, and I did not know where to look. Gradually, though, the awkwardness wore off and I began really tasting things: bitter leaves, sweet squash, the heat of the bowl between my palms. By dessert, I did not want the silence to end.</div>
      <div>Once dinner ends, voices come back. Most people move on to the lounge by the fire, a room of kilim rugs and low seats, and talking with strangers you have just sat in silence beside turns out to be one of the best parts of the whole visit.</div>
      {{lounge}}
      <h2>From medieval hermitage to modern retreat</h2>
      {{forest}}
      <div>Eremito makes more sense once you know a little about <a href="/umbria-tours">Umbria</a>. Italians call it <em>il cuore verde d’Italia</em>, the green heart of the country, and it feels like a less polished, less crowded Tuscany: thick woods of oak and chestnut, waterfalls and rivers, and towns perched on rock. Faith runs deep here too. <a href="/tours/assisi-by-train-from-rome">Assisi</a> is the birthplace of Saint Francis, who founded his order in 1209, and from the 11th to the 13th century the region filled with hundreds of monasteries and hermitages.</div>
      <div>Many of these were <em>eremi</em>: holy sites on lonely hilltops, well away from the towns. Yet they were rarely cut off. Farming families gathered around them to grow crops, make oil and wine and gather chestnuts, and a good number of today’s Umbrian hill villages began life as these little self-sufficient communities.</div>
      <div>The man behind Eremito, <strong>Marcello Murzilli</strong>, spent many years working outside Italy. Returning to Rome, he found the pace of life there exhausting, and worried about how a hurried life pushes the important things aside. He went looking for answers in monasteries across the country, and eventually came upon a ruined 14th-century hermitage on Monte Peglia, close to the village of Parrano and roughly 80 km from Assisi. One look at the view, he says, was enough. The rebuilding took years, using local stone and old building methods, and the hotel welcomed its first guests in 2009.</div>
      <h2>A day in the life of a modern monk</h2>
      {{corridor}}
      <div>There are 18 rooms, called <em>celluzze</em> (little cells). Each is roughly nine square metres and contains one narrow bed, a little writing desk, paper and a pen to write with, and not much more. Stone walls are thick, windows are small and set deep, and the linen is plain but comfortable. With no wi-fi, no TV and almost no signal, most guests simply leave their phones off from arrival to departure. That first night, I kept reaching for mine out of habit. By the second morning, I had forgotten where I had put it.</div>
      <div>Each day follows a loose monastic timetable, with time alone balanced by a few shared moments:</div>
      <ul>
        <li><strong>07:30</strong> – meditation in the chapel on the roof, for anyone who wants it</li>
        <li><strong>08:00</strong> – yoga, in a studio whose large windows face the mountains</li>
        <li><strong>Breakfast</strong> – eggs, fruit and locally baked bread</li>
        <li><strong>Late morning</strong> – your own time: walk the signposted paths to nearby hamlets, read in the library, write, or just sit in the sun</li>
        <li><strong>Lunch</strong> – eaten together with the other guests</li>
        <li><strong>Evening</strong> – the silent dinner, then the fireside lounge</li>
      </ul>
      {{yoga}}
      <div>Your stay also includes a little spa corner with a steam room and a hot tub. A few guests offer to lend a hand in the kitchen or the vegetable garden, the way monks shared the work of the house. Some decide not to speak at all for their whole stay. No one questions either choice.</div>
      <h2>Living lightly, and why offline is the new luxury</h2>
      <div>Just as the old monasteries lived off their surroundings, so does Eremito. Its electricity comes from the sun and from geothermal heat, an organic garden supplies vegetables and herbs, and a spring nearby provides the water. The business holds B Corp certification, and its land lies within the Monte Peglia UNESCO Biosphere Reserve, some 3,000 hectares of protected woodland surrounding a long-dead volcano.</div>
      {{valley}}
      <div>Without machinery running, what you hear at night is owls, and wind moving through the branches. Early in the day, a stroll through the herb beds leaves you in a cloud of thyme, sage and rosemary.</div>
      <div>According to manager Laura Neri, demand rose sharply after the pandemic, as people came to see switching off entirely as something they genuinely needed rather than an indulgence. Murzilli recalls a time when a holiday without connection struck people as mad; today guests request it and treat it as a luxury. Burnout brings many visitors here, and a fair number return every year.</div>
      <div>When I left, I drove down the forest road with the radio off, and I did not turn my phone on until I reached the motorway. I think that is the best review I can give.</div>
      <h2>Who Eremito is for</h2>
      <div>Eremito makes no attempt to please everyone. It is built around people travelling alone (couples can sometimes be accommodated), and children are not accepted. Come for stillness, a simple life and room to think; don’t come to be entertained. Anyone who can’t do without a gym, a bar or room service should look elsewhere.</div>
      <div>But if you are tired, if you have been looking at screens for too long, if you want a few days to read, walk, sleep and listen, it may be exactly what you need. It also pairs beautifully with the rest of Umbria and southern Tuscany. <a href="/tours/orvieto-and-civita-di-bagnoregio">Orvieto</a>, with its extraordinary cathedral, is less than an hour away. Assisi, Todi and Lake Trasimeno are within easy reach. I often suggest a few days of hill towns and wine first, and Eremito at the end, to slow down before going home.</div>
      <h2>Before or after Eremito: slow Umbria</h2>
      <div>Eremito is a wonderful way to end a trip, and southern Umbria is a wonderful place to spend the days before it.</div>
      <div><strong>Orvieto</strong>, less than an hour away, sits on a great cliff of volcanic rock. Its cathedral has one of the most dazzling façades in Italy, and inside, Luca Signorelli’s frescoes of the end of the world are worth the trip alone. Below the town, a maze of Etruscan and medieval caves and wells runs through the rock.</div>
      <div><strong>Civita di Bagnoregio</strong>, just across the border in Lazio, is a tiny village on a crumbling hilltop, reached only by a long footbridge. Arrive early and you may have it almost to yourself.</div>
      <div><strong>Todi</strong>, <strong>Spello</strong> and <strong>Assisi</strong> are each an easy drive, and the wines of Orvieto and Montefalco make every lunch an occasion.</div>
      <div>For those who enjoy slow travel, the ideal plan is three or four nights of hill towns and wine first, then two or three nights at Eremito, then home. You arrive at the hermitage already slowed down by Umbria, and you leave it rested enough to face the airport.</div>
      {{orvieto}}
      {{civita}}
      <h2>Plan your stay</h2>
      <ul>
        <li><strong>Who it’s for:</strong> adults only. Mainly solo guests; couples can sometimes be booked.</li>
        <li><strong>Rate:</strong> from €220 per night, all-inclusive (meals, wine, herbal teas, yoga, meditation, spa, jeep transfer from the car park). No single supplement.</li>
        <li><strong>Extras:</strong> tourist tax only, €1 per person per night for the first two nights.</li>
        <li><strong>Minimum stay:</strong> 2 nights. I recommend at least three: it takes a day to switch off.</li>
        <li><strong>Open:</strong> most of the year, apart from a short winter closure.</li>
        <li><strong>Getting there:</strong> about 2 hours (135 km) from Rome; the closest station is Fabro Ficulle.</li>
        <li><strong>Address:</strong> Località Tarina 2, 05010 Parrano (Terni), Umbria.</li>
        <li><strong>Upcoming retreats:</strong> Eremito retreat, 5–9 May 2027; “The art of inhabiting yourself”, 10–16 May 2027.</li>
      </ul>
      <h2>My tips before you go</h2>
      <ul>
        <li><strong>Tell people you will be offline.</strong> Then you will not worry about it.</li>
        <li><strong>Bring a real book and good walking shoes.</strong> The trails are beautiful and the library is small.</li>
        <li><strong>Pack layers.</strong> Stone buildings and forest evenings are cool, even in summer.</li>
        <li><strong>Try the silence at least once.</strong> Even if you are nervous, the silent dinner is the heart of the experience.</li>
        <li><strong>Do not plan too much around it.</strong> The whole point is to arrive with nothing to do.</li>
      </ul>
      <div><strong>Sometimes the greatest luxury is not what a hotel gives you. It is what it takes away.</strong></div>
  YAML

  FIELDS = %w[slug title author_name author_role inspired_by excerpt meta_title meta_description region topics
              cta_heading cta_text cta_links newsletter_heading newsletter_text footnote].freeze

  def up
    article = NewsletterArticle.find_by(slug: POST["slug"])
    article&.update_columns(status: "draft", updated_at: Time.current)

    if Post.exists?(slug: POST["slug"])
      say "#{POST["slug"]}: already exists, skipped"
      return
    end

    post = Post.create!(**POST.slice(*FIELDS).symbolize_keys,
                        hero_image_alt: POST.dig("hero_image", "alt"), hero_image_caption: POST.dig("hero_image", "caption"),
                        body: body_with_images, published_at: Time.zone.parse(POST["published_at"].to_s), status: "published")
    post.hero_image.attach(analyzed_blob(POST["hero_image"]))
    say "#{post.title}: added"

    return unless article

    moved = PlanningArticle.where(article_type: "NewsletterArticle", article_id: article.id)
                           .update_all(article_type: "BlogPost", article_id: post.id, updated_at: Time.current)
    say "Further reading on #{moved} tour pages now points to the blog post"
  end

  def down
    post = Post.find_by(slug: POST["slug"])
    article = NewsletterArticle.find_by(slug: POST["slug"])
    if post && article
      PlanningArticle.where(article_type: "BlogPost", article_id: post.id)
                     .update_all(article_type: "NewsletterArticle", article_id: article.id, updated_at: Time.current)
    end
    post&.destroy!
    article&.update_columns(status: "published", updated_at: Time.current)
  end

  private

  # Swaps each {{name}} placeholder for an ActionText attachment of the uploaded photo.
  def body_with_images
    POST["body"].gsub(/\{\{(\w+)\}\}/) do
      image = POST["images"].fetch(Regexp.last_match(1))
      blob = analyzed_blob(image)
      %(<action-text-attachment sgid="#{blob.attachable_sgid}" content-type="image/webp" ) +
        %(filename="#{ERB::Util.h(File.basename(image["file"]))}" caption="#{ERB::Util.h(image["caption"])}"></action-text-attachment>)
    end
  end

  # The photo uploaded now, not when the migration's transaction commits, so its size can be read for the page's
  # width and height attributes. Its alt text goes in the blob's metadata.
  def analyzed_blob(image)
    ActiveStorage::Blob.create_and_upload!(io: Rails.root.join(IMAGE_DIR, image["file"]).open,
                                           filename: File.basename(image["file"]), content_type: "image/webp",
                                           metadata: { "alt" => image["alt"] }).tap(&:analyze)
  end
end
