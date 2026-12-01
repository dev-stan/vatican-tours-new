# Adds the "Eremito: a Vacation for the Soul in Umbria" newsletter article: a stay at Eremito, an offline retreat built on
# a 14th-century hermitage on Mount Peglia, based on BBC Travel's November 2026 feature. The content is frozen here so
# later edits elsewhere can't change what this migration does. If the post already exists it is left alone. There is
# no promo box and no linked tours. Photos (courtesy of Eremito) live in app/assets/images/newsletter. In the body, a
# line {{name}} becomes an inline photo: the image is uploaded as an Active Storage blob and embedded as an ActionText
# attachment with its caption.
class AddEremitoUmbriaArticle < ActiveRecord::Migration[8.1]
  # The model as it was when this migration was written.
  class Article < ActiveRecord::Base
    self.table_name = "newsletter_articles"
    def self.polymorphic_name = "NewsletterArticle"

    has_rich_text :body
    has_one_attached :hero_image
  end

  IMAGE_DIR = "app/assets/images/newsletter"

  ARTICLE = YAML.safe_load(<<~'YAML')
    slug: eremito-vacation-for-the-soul-umbria
    title: "Eremito: a Vacation for the Soul in Umbria"
    published_at: 2026-11-30 00:00
    excerpt: No wi-fi, no TV, no phone signal and dinner eaten in total silence. Deep in an Umbrian forest, a hotel built on a 14th-century hermitage sells the rarest luxury of all.
    meta_title: "Eremito, Umbria: the Offline Hotel Where Guests Live Like Monks"
    meta_description: "A stay at Eremito, an 18-room retreat on a 14th-century hermitage in Umbria: silent candle-lit dinners, monk-style cells, yoga, rates and how to book."
    hero_image: eremito-hero-hermitage.webp
    images:
      exterior:
        file: eremito-01-hermitage-exterior.webp
        caption: Eremito is built on the foundations of a 14th-century hermitage
      refectory:
        file: eremito-02-refectory.webp
        caption: The refectory, where dinner is eaten in silence
      lounge:
        file: eremito-03-stone-lounge.webp
        caption: Kilim cushions and candlelight in one of the stone lounges
      forest:
        file: eremito-04-monte-peglia-forest.webp
        caption: The hotel sits within the forests of the Monte Peglia UNESCO Biosphere Reserve
      corridor:
        file: eremito-05-candlelit-corridor.webp
        caption: Candle-lit corridors lead to the celluzze
      yoga:
        file: eremito-06-yoga-studio.webp
        caption: The yoga studio looks out over the surrounding mountains
    body: |
      {{exterior}}
      <div><em>No wi-fi, no TV, no phone signal and dinner eaten in total silence. Deep in an Umbrian forest, a hotel built on a 14th-century hermitage is selling the rarest luxury of all: being left alone with your thoughts.</em></div>
      <div>There are hotels that promise to help you switch off, and then there is Eremito. Perched on the wooded slopes of Mount Peglia in southern Umbria, this 18-room retreat asks guests to hand over almost everything modern life runs on. Phones go quiet, laptops stay closed, and each evening a gong signals the start of a candle-lit meal where nobody speaks.</div>
      <div>The idea sounds radical, yet more and more travellers are signing up. A recent <a href="https://www.bbc.com/travel/article/20261126-the-italian-hotel-where-guests-live-like-monks">BBC Travel feature</a> spent time inside its stone walls. One of the resident yoga teachers summed the place up in a single line: it’s “like a vacation for the soul.” Here’s what a stay actually looks like, and how to book one.</div>
      <h2>Dinner in Silence</h2>
      {{refectory}}
      <div>Every night at Eremito follows the same ritual. Guests gather outside the refectory, a gong sounds, and from that moment nobody talks until the meal is over. Inside the vaulted stone hall, diners sit along one side of long wooden tables facing a row of candles, just as monks once did. Gregorian chant plays softly in the background.</div>
      <div>The four-course menu is vegetarian, seasonal and simple. On the BBC’s visit in November it opened with local endive, walnuts and pecorino, followed by a velvety squash and chestnut soup scented with thyme.</div>
      <div>First-timers often find it awkward. Every crunch and sip seems amplified, and sitting wordlessly beside a stranger takes getting used to. But most guests report the same shift partway through: without conversation to fill the space, attention moves to taste, texture and the moment itself. Time seems to slow down.</div>
      <div>Afterwards, the silence lifts. Many guests drift to the fireside lounge, with its red kilim rugs and low ottomans, where conversations with fellow travellers can become a highlight of the stay.</div>
      {{lounge}}
      <h2>From Medieval Hermitage to Modern Retreat</h2>
      {{forest}}
      <div>Umbria is often called the green heart of Italy: a wilder, quieter neighbour to Tuscany, full of dense woods, waterfalls and hilltop towns. It is also deeply spiritual ground. Saint Francis founded his order in Assisi in 1209, and between the 11th and 13th centuries more than 300 monasteries were built across the region.</div>
      <div>Many sat in <em>eremi</em>, remote hilltop spots considered sacred. According to architecture professor Stefano Bertocci of the University of Florence, these communities ran what we would now call a sustainable local economy. Villagers settled nearby to join in olive milling, winemaking and chestnut harvesting, which is how many of Umbria’s hilltop villages began.</div>
      <div>Eremito’s founder, Marcello Murzilli, came to the idea after years abroad. Returning to Rome, he was struck by how fast people were living and how easily that pace makes us forget what matters. After time spent in monasteries around Italy, he found the ruins of a 14th-century hermitage near the village of Parrano, about 80km south-west of Assisi. He knew from the view alone that this was the spot. Eremito opened in 2009.</div>
      <h2>A Day in the Life of a Modern Monk</h2>
      {{corridor}}
      <div>Guests sleep in one of 18 <em>celluzze</em>, or cells. At around 9 square metres, each holds a single bed, a small desk, a notebook and a pen, and little else. There is no wi-fi, no TV and generally no mobile signal, so devices tend to stay switched off for the whole stay.</div>
      <div>The days borrow the rhythm of monastic life, mixing solitude with moments of community:</div>
      <ul>
        <li><strong>07:30</strong> – optional meditation in the rooftop chapel</li>
        <li><strong>08:00</strong> – yoga in a studio with big windows onto the mountains</li>
        <li><strong>Breakfast</strong> – local bread, fruit and eggs</li>
        <li><strong>Late morning</strong> – free time: hiking marked trails to nearby hamlets, reading in the library, journaling or simply sitting in the sun</li>
        <li><strong>Lunch</strong> – a communal meal with the other guests</li>
        <li><strong>Evening</strong> – the silent dinner, then the fireside lounge</li>
      </ul>
      {{yoga}}
      <div>The rate also covers a relaxation area with a steam bath and jacuzzi. Some guests even ask to help in the garden or kitchen, to feel part of community life as the monks once were. Others choose to stay silent for their entire visit.</div>
      <h2>Living Lightly, and Why Offline Is the New Luxury</h2>
      <div>Like the monasteries that inspired it, Eremito makes the most of what’s around it. Power comes from geothermal energy and solar panels, vegetables and herbs grow in an organic garden, and water is drawn from a nearby spring. The hotel is a certified B Corporation and sits inside the Monte Peglia UNESCO Biosphere Reserve, a 3,000-hectare protected forest around an extinct volcano.</div>
      <div>With no generators humming, the dominant sounds are owls and wind in the trees. Walking through the herb garden, the scents of rosemary, sage and thyme become hard to miss.</div>
      <div>Manager Laura Neri says interest jumped after Covid, when many people realised that going fully offline is a genuine psychological need. Murzilli notes that people once thought an offline stay was crazy; now guests ask for it and see it as a kind of luxury. Several guests the BBC met had come after burnout, and some return year after year.</div>
      <h2>Plan Your Stay</h2>
      <ul>
        <li><strong>Who it’s for:</strong> adults only; designed for solo travellers, couples occasionally accommodated.</li>
        <li><strong>Rate:</strong> from €220 per night, all-inclusive (meals, wine, herbal teas, yoga, meditation, spa, jeep transfer from the car park). No single supplement.</li>
        <li><strong>Extras:</strong> tourist tax only, €1 per person per night for the first two nights.</li>
        <li><strong>Minimum stay:</strong> 2 nights.</li>
        <li><strong>Open:</strong> most of the year, apart from a short winter closure.</li>
        <li><strong>Getting there:</strong> about 2 hours (135km) from Rome; the nearest train station is Fabro Ficulle.</li>
        <li><strong>Address:</strong> Località Tarina 2, 05010 Parrano (Terni), Umbria.</li>
        <li><strong>Contact:</strong> +39 0763 891010 · info@eremito.com · <a href="https://www.eremito.com/en/">eremito.com</a></li>
      </ul>
      <div><strong>Upcoming retreats:</strong></div>
      <ul>
        <li>Sanctuary retreat: 6–11 December 2026</li>
        <li>Eremito retreat: 5–9 May 2027</li>
        <li>“The art of inhabiting yourself”: 10–16 May 2027</li>
      </ul>
      <div><strong>More photos from eremito.com:</strong> <a href="https://www.eremito.com/wp-content/uploads/2026/04/Eremo-Medievale-Contemporaneo.jpg">entrance at night</a> · <a href="https://www.eremito.com/wp-content/uploads/2026/04/Celluzze-Camere-Eremito.jpg">a celluzza</a> · <a href="https://www.eremito.com/wp-content/uploads/2026/04/472330692_17986784789777294_5165452875871440864_n-1-e1790101385274-1319x1200.jpg">aerial view</a> · <a href="https://www.eremito.com/wp-content/uploads/2026/08/eremito-salone-camino-1.jpg">fireside lounge</a> · <a href="https://www.eremito.com/wp-content/uploads/2026/04/Giardino-Eremito-per-Pasti-allAperto.jpg">garden table</a> · <a href="https://www.eremito.com/wp-content/uploads/2026/04/MRF7293-luna-scaled-1200x798.jpg">chapel at night</a></div>
      <h2>Sources</h2>
      <ul>
        <li>Vittoria Traverso, <a href="https://www.bbc.com/travel/article/20261126-the-italian-hotel-where-guests-live-like-monks">“It’s like a vacation for the soul”: The Italian hotel where guests live like monks</a>, BBC Travel, November 2026</li>
        <li><a href="https://www.eremito.com/en/">Eremito official website</a>, rates and retreat dates as listed on 30 November 2026</li>
        <li>All photos courtesy of Eremito</li>
      </ul>
  YAML

  def up
    if Article.exists?(slug: ARTICLE["slug"])
      say "#{ARTICLE["slug"]}: already exists, skipped"
      return
    end

    article = Article.create!(
      **ARTICLE.slice("slug", "title", "excerpt", "meta_title", "meta_description").symbolize_keys,
      body: body_with_images,
      published_at: Time.zone.parse(ARTICLE["published_at"].to_s),
      status: "published"
    )

    article.hero_image.attach(image_upload(ARTICLE["hero_image"]))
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
      blob = ActiveStorage::Blob.create_and_upload!(**image_upload(image["file"]))
      %(<action-text-attachment sgid="#{blob.attachable_sgid}" content-type="image/webp" ) +
        %(filename="#{ERB::Util.h(image["file"])}" caption="#{ERB::Util.h(image["caption"])}"></action-text-attachment>)
    end
  end

  def image_upload(file)
    { io: Rails.root.join(IMAGE_DIR, file).open, filename: file, content_type: "image/webp" }
  end
end
