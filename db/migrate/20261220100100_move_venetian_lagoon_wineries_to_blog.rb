# Moves "The Wineries of the Venetian Lagoon" from the newsletter to the blog, filed under Venice. The newsletter
# article is unpublished (the route /newsletter/venetian-lagoon-wineries now 301s to /blog/venetian-lagoon-wineries),
# which also takes it off the newsletter list and the sitemap. The content is frozen here so later edits elsewhere
# can't change what this migration does. If the blog post already exists it is left alone. Photos live in
# app/assets/images/blog; in the body, a line {{name}} becomes an inline photo, uploaded as an Active Storage blob
# (its alt text in the blob's metadata) and embedded as an ActionText attachment with its caption.
#
# The cicchetti photo in the design (venetian-cicchetti-white-wine) is a watermarked Shutterstock preview, so it is
# left out until the licensed file is bought. It goes after the paragraph ending "…wine and the sea belong together."
class MoveVenetianLagoonWineriesToBlog < ActiveRecord::Migration[8.1]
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

  # Its own transaction instead, so the post can be dated after the touches that happen as it commits (see up).
  disable_ddl_transaction!

  IMAGE_DIR = "app/assets/images/blog"

  POST = YAML.safe_load(<<~'YAML')
    slug: venetian-lagoon-wineries
    title: The Wineries of the Venetian Lagoon
    published_at: 2026-11-07 09:00
    author_name: Bianca Foscari
    author_role: a licensed guide in Venice
    excerpt: For centuries the lagoon islands fed Venice. On Mazzorbo, Dorona, the golden grape of the Venetian Republic, grows again in salty sand, a short walk from Burano and Torcello.
    meta_title: Venetian Lagoon Wineries & Dorona Wine | Vatican Tours Inc
    meta_description: Taste Dorona, the golden grape of the Venetian Republic, in a walled vineyard on Mazzorbo, then explore Burano and Torcello with a local Venice guide.
    region: Venice
    topics: Wine, Islands
    hero_image:
      file: mazzorbo-vineyard-bell-tower-venice-lagoon.webp
      alt: The walled vineyard and bell tower of Mazzorbo in evening light, with the lagoon and Torcello's bell tower on the horizon.
      caption: The walled vineyard on Mazzorbo, with the bell tower of Torcello on the horizon.
    images:
      aerial:
        file: mazzorbo-walled-vineyard-aerial.webp
        alt: "Aerial view of Mazzorbo: the walled vineyard and vegetable plots beside the bell tower, surrounded by lagoon water."
        caption: "Mazzorbo from above: vines, vegetable plots and the old bell tower, all inside the walls of a former monastery garden."
      grapes:
        file: dorona-grapes-on-the-vine.webp
        alt: Bunches of golden Dorona grapes hanging on the vine.
        caption: Dorona grapes on the vine, turning gold as the harvest approaches.
      burano:
        file: burano-painted-houses-canal.webp
        alt: Burano's brightly painted houses lining a canal with small moored boats.
        caption: Burano, a short walk across the wooden bridge from the walled vineyard on Mazzorbo.
      torcello:
        file: torcello-basilica-santa-maria-assunta-aerial.webp
        alt: "Aerial view of Torcello: the basilica and bell tower among cypresses, canals and the marshes of the northern lagoon."
        caption: Torcello, with the basilica of Santa Maria Assunta and its bell tower rising above the marshes of the northern lagoon.
    cta_heading: Let us plan your day in the lagoon
    cta_text: Want to taste the wines of the lagoon where they grow? I can arrange a private boat from your hotel, a vineyard visit and tasting on Mazzorbo, lunch on the water, and a slow route home past Burano, Torcello and the quiet islands of the northern lagoon.
    cta_links:
      Help plan my trip →: /plan-your-trip/
      Check our Venice tours and experiences →: /venice-tours
    newsletter_heading: Stay close to Italy
    newsletter_text: Join our newsletter for new stories, quieter visiting times and travel ideas. Once a month, no spam.
    footnote: Opening times, tasting formats and prices for lagoon wineries change from season to season, and many visits are by appointment only. Check with the estate, or ask us, before you go.
    body: |
      <div>The boat had barely left the Fondamente Nove when Venice began to disappear behind us, and with it the crowds, the selfie sticks and the noise. Forty minutes later I was standing in a vineyard, with salt in the air, a medieval bell tower above my head, and a glass of something golden in my hand that <strong>tasted like nowhere else in Italy</strong>.</div>
      <h2>A Venice most visitors never see</h2>
      <div>Most people who come to Venice spend their whole stay inside a few square kilometres: San Marco, the Rialto, the Accademia, perhaps a gondola at sunset. I understand why. The city is overwhelming in the best possible way, and there is never enough time. But every time I plan a Venice trip for a client, I try to steal half a day for the lagoon, because that is where I find the Venice that existed before the postcards.</div>
      <div>The day I took the vaporetto out to Mazzorbo, it was a grey morning in late September. The water was flat and silver, the islands floated on it like sketches, and the only sounds were the engine and the gulls. We passed San Michele, the cemetery island with its cypresses and white walls, then Murano, then long stretches of nothing but marsh, wooden channel markers and the occasional fisherman in a flat-bottomed boat. Then the brick bell tower of Mazzorbo appeared, leaning slightly, as bell towers in the lagoon tend to do, and beside it, behind a brick wall, rows of vines.</div>
      {{aerial}}
      <div>It is a small shock, the first time. You do not expect a vineyard in Venice. And yet for centuries, this is exactly what the lagoon was: the city’s kitchen garden, its fish market and its wine cellar.</div>
      <h2>The lagoon that fed a republic</h2>
      <div>It is easy to forget that Venice was never only the city we see today. For most of its history, the islands of the lagoon fed it. Market gardens on Sant’Erasmo and the other islands grew vegetables for the Rialto market. Fishermen worked the shallow waters and the <em>valli</em>, the enclosed fish farms at the edges of the lagoon. And monasteries and noble families planted vineyards on the islands to supply their own tables, and those of the city.</div>
      <div>Then, slowly, almost all of it disappeared. Plague, floods and the pull of the mainland emptied many of the smaller islands. Families moved to Mestre and the Veneto in search of work. Salt water, rising tides and simple neglect did the rest. The great flood of 1966, when the water rose higher than anyone could remember, is often remembered as the moment the old lagoon gardens and vineyards finally gave up.</div>
      <div>For decades, the idea of “Venetian wine” meant wine from the hills of the Veneto, not from Venice itself. Then a handful of growers decided to bring the vines back.</div>
      <h2>The golden grape of the Republic</h2>
      <div>The story everyone tells, and the one I love most, is the story of <strong>Dorona</strong>.</div>
      <div>Dorona is a golden-skinned grape that was once grown across the lagoon and poured at the tables of the Venetian Republic. Its name comes from its colour: <em>d’oro</em>, golden. Over the centuries it almost vanished, and by the end of the twentieth century it survived only as a handful of old vines in private gardens on the islands, more curiosity than crop.</div>
      <div>Those last vines were tracked down, cuttings were taken, and the grape was replanted inside a walled vineyard on <strong>Mazzorbo</strong>, the quiet island joined to Burano by a wooden footbridge. Today the vines grow in neat rows beside the bell tower of the old church, inside walls that once protected a monastery garden. Around them are vegetable plots, fruit trees and a small orchard, a reminder of what the island used to be.</div>
      {{grapes}}
      <div>The wine that comes from these vines is unlike anything else I have tasted in Italy. It is amber in the glass, because the grapes are left in contact with their skins for a while, in the old way. On the nose it is honey, dried apricot and something like sea air. In the mouth it is dry, textured and, unmistakably, a little salty. Production is tiny, measured in a few thousand bottles a year, and the bottles themselves are treated like jewellery. This is not a wine you drink every day. It is a wine you remember.</div>
      <h2>Vines in salty sand</h2>
      <div>Standing in that vineyard, you begin to understand why so few people try to grow grapes in the lagoon.</div>
      <div>The soil is sand and silt, full of salt. The water table sits just below the roots. In autumn and winter, when the <em>acqua alta</em> comes, the highest tides can push sea water into the rows. There are no tractors on most of these islands; everything is done by hand, and everything, from the equipment to the harvested grapes, travels by boat. Vines that grow here have to be stubborn.</div>
      <div>That struggle is part of what you taste. Lagoon whites tend to be bright, mineral and saline, with a freshness that makes them almost dangerously easy to drink with food. They are made for the <em>cicchetti</em> of Venice, the small bites served in the city’s <em>bàcari</em>: creamed salt cod on grilled polenta, sardines <em>in saor</em> with sweet onions and raisins, tiny fried fish, soft-shell crabs in spring. Once you have tasted a salty lagoon white with a plate of <em>moeche</em>, you will understand why Venetians have always believed that wine and the sea belong together.</div>
      <div>Dorona is the most famous, but it is not the only story. On <strong>Sant’Erasmo</strong>, the long, flat island that Venetians still call the city’s vegetable garden, a few growers have planted vineyards alongside the famous purple artichokes. Small projects on other islands have revived old plots with the help of local volunteers. Each bottle is a little act of stubbornness, and the growers will happily tell you which island, sometimes which row, it came from.</div>
      <h2>Mazzorbo, Burano and Torcello: the perfect lagoon day</h2>
      <div>What I love most about a lagoon wine day is that the vineyard is never the whole story. It is the excuse for one of the most beautiful days you can spend in Venice.</div>
      <div><strong>Mazzorbo</strong> itself is almost silent. A handful of houses, a few gardens, a footpath along the water and the bell tower. Walk along the edge of the vineyard and you can look across the water to the colours of Burano. There is a restaurant inside the estate, and lunch here, with vegetables from the garden and fish from the lagoon, is one of my favourite meals in the Veneto.</div>
      <div>Cross the wooden bridge and you are in <strong>Burano</strong>, the island everyone photographs: houses painted in pink, turquoise, ochre, lime and violet, laundry strung across the canals, old women still making lace in doorways. In the middle of the day it can be busy. In the late afternoon, when the day-trippers have gone, it is magical.</div>
      {{burano}}
      <div>A short boat ride further north is <strong>Torcello</strong>, which I think is the most moving place in the whole lagoon. This was once a town of thousands of people, older than Venice itself. Today it is a handful of houses, a few restaurants, a canal path through the reeds and the great basilica of <strong>Santa Maria Assunta</strong>, with its golden Byzantine mosaics of the Last Judgement. Climb the bell tower and you see the entire northern lagoon spread around you: marshes, channels, islands, and on a clear day, the Dolomites in the distance.</div>
      {{torcello}}
      <div>Then, as the light softens, take the slow way back. Ask your boatman to pass the abandoned islands of the northern lagoon, with their ruined monasteries, old gunpowder stores and quarantine stations, now taken over by trees and birds. Herons stand motionless in the shallows. Cormorants dry their wings on the wooden posts. And then, slowly, the domes and towers of Venice rise out of the water ahead of you, as they have risen for every traveller for a thousand years.</div>
      <div>I have done this trip with honeymooners, with families with teenagers and with a group of retired wine collectors, and every one of them told me afterwards that it was the day they remembered most.</div>
      <h2>Why the lagoon is worth it</h2>
      <div>The lagoon is not a secret. But it is a different Venice: salt marshes instead of crowds, birds instead of selfie sticks, winemakers instead of souvenir sellers. It reminds you that Venice was never only a museum; it was a living landscape of water, islands and people who made a living from both.</div>
      <div>It also changes the way you see the city when you go back. After a day in the lagoon, the canals of Venice no longer look like a stage set. They look like what they are: the busiest part of a great watery world that stretches for kilometres in every direction.</div>
      <h2>Planning tips</h2>
      <ul>
        <li><strong>Go in the morning.</strong> The light is best, the water is usually calmer, and you reach Burano before the midday crowds. End the day on Torcello or on the water.</li>
        <li><strong>Book your vineyard visit in advance.</strong> Lagoon wineries are tiny, and visits and tastings are usually by appointment. Some are open only part of the year.</li>
        <li><strong>Public boat or private boat?</strong> The vaporetto from Fondamente Nove reaches Mazzorbo, Burano and Torcello, and is perfectly good. A private boat lets you choose your own route, stop where you like and see the abandoned islands that no public line serves.</li>
        <li><strong>Best seasons:</strong> late spring for long light and green vines, and September for the harvest, when the Dorona grapes turn gold. Winter is quiet and atmospheric, but some places close.</li>
        <li><strong>Wear sensible shoes.</strong> You will walk on gravel paths, wooden bridges and through vineyards.</li>
        <li><strong>Bring cash and patience.</strong> Island bars and small shops do not always take cards, and boats run on lagoon time.</li>
        <li><strong>Buy a bottle as a souvenir,</strong> but remember production is tiny and prices reflect it. The best way to drink lagoon wine is with lunch, a few metres from where it grew.</li>
        <li><strong>Combine it with cicchetti.</strong> Before or after your lagoon day, spend an evening in a Venetian bàcaro with a glass of local white and a plate of small bites. It is the perfect way to understand where the wine belongs.</li>
      </ul>
      <div><strong>Venice is a city you see. The lagoon is a place you taste.</strong> Give it half a day, and it may become the part of Venice you remember most.</div>
  YAML

  FIELDS = %w[slug title author_name author_role excerpt meta_title meta_description region topics cta_heading cta_text
              cta_links newsletter_heading newsletter_text footnote].freeze

  def up
    NewsletterArticle.where(slug: POST["slug"]).update_all(status: "draft", updated_at: Time.current)

    if Post.exists?(slug: POST["slug"])
      say "#{POST["slug"]}: already exists, skipped"
      return
    end

    published_at = Time.zone.parse(POST["published_at"].to_s)
    post = Post.transaction do
      Post.create!(**POST.slice(*FIELDS).symbolize_keys,
                   hero_image_alt: POST.dig("hero_image", "alt"), hero_image_caption: POST.dig("hero_image", "caption"),
                   body: body_with_images, published_at:, status: "published").tap do |post|
        post.hero_image.attach(analyzed_blob(POST["hero_image"]))
      end
    end
    # The story is unchanged since it first went out, so the page shows its date, not "Updated <today>". Only now:
    # the body and photo touch the post as their transaction commits.
    post.update_columns(created_at: published_at, updated_at: published_at)
    say "#{post.title}: added"
  end

  def down
    Post.find_by(slug: POST["slug"])&.destroy!
    NewsletterArticle.where(slug: POST["slug"]).update_all(status: "published", updated_at: Time.current)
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
