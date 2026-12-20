# Moves "The Music of St Peter's Basilica" from the newsletter (/newsletter/music-of-st-peters-basilica) to the blog
# (/blog/music-of-st-peters-basilica), with the redesigned story: a personal opening, the author's byline, a
# "Recommended listening" box with its album cover under each composer, planning tips, two new photos and a call to
# action. Tour pages that listed the newsletter article under "Further reading" list the blog post instead, and the
# newsletter article is then deleted; its old address redirects to the blog post (NewsletterArticlesController#show).
#
# The content is frozen here so later edits elsewhere can't change what this migration does. If the blog post already
# exists it is left alone. Photos are paths under app/assets/images; in the body, {{name}} becomes an inline photo,
# uploaded as an Active Storage blob (its alt text in the blob's metadata) and embedded as an ActionText attachment.
class MoveMusicOfStPetersBasilicaToBlog < ActiveRecord::Migration[8.1]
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
  SLUG = "music-of-st-peters-basilica"

  POST = YAML.safe_load(<<~'YAML')
    slug: music-of-st-peters-basilica
    title: "The Music of St Peter’s Basilica: Palestrina, Benevoli and Corelli"
    published_at: 2026-11-16 00:00
    excerpt: Discover the musical heritage of the Vatican through three great composers who shaped the sound of Renaissance and Baroque Rome.
    meta_title: "The Music of St Peter’s Basilica: Palestrina to Corelli"
    meta_description: "Palestrina, Benevoli and Corelli: discover the music of St Peter’s Basilica, the Cappella Giulia choir, three recordings to hear, and how to hear it in Rome."
    region: Rome
    topics: Vatican, Music
    author_name: Peter Zalewski
    author_role: owner, Vatican Tours Inc
    hero_image:
      file: newsletter/st-peters-music-hero-baldachin-liturgy.webp
      alt: Clergy and congregation at a liturgy around Bernini’s bronze Baldachin in St Peter’s Basilica, seen from above
      caption: A liturgy beneath Bernini’s Baldachin in St Peter’s Basilica.
    images:
      palestrina:
        file: blog/st-peters-music-palestrina-missarum-liber-tertius-portrait.webp
        alt: Title page of Palestrina’s Missarum liber tertius, printed in Rome in 1570, beside a portrait of Palestrina holding the score of the Missa Papae Marcelli
        caption: "Left: title page of Palestrina’s Missarum liber tertius, printed in Rome in 1570. Right: Palestrina holding the score of the Missa Papae Marcelli."
      palestrina_cover:
        file: blog/palestrina-missa-papae-marcelli-dg-cover.webp
        alt: "Album cover: Palestrina, Missa Papae Marcelli and motets, Sistine Chapel Choir, Massimo Palombella (Deutsche Grammophon)"
      choirs:
        file: newsletter/st-peters-music-01-multiple-choirs.webp
        alt: A choir and Baroque instrumental ensemble performing in a richly decorated Roman church, with a second group in the organ gallery
        caption: Multiple choirs and instrumental groups in performance.
      manuscript:
        file: newsletter/st-peters-music-02-choirbook-manuscript.webp
        alt: An open seventeenth-century choirbook with hand-copied music and painted coats of arms
        caption: A seventeenth-century music manuscript.
      benevoli_cover:
        file: blog/benevoli-missa-tu-es-petrus-coro-cover.webp
        alt: "Album cover: Orazio Benevoli, Missa Tu es Petrus, mass for four choirs, I Fagiolini, Robert Hollingworth (CORO)"
      corelli:
        file: newsletter/st-peters-music-03-arcangelo-corelli.webp
        alt: Engraved portrait of the composer and violinist Arcangelo Corelli in a long curled wig
        caption: Arcangelo Corelli.
      cancelleria:
        file: newsletter/st-peters-music-04-palazzo-della-cancelleria.webp
        alt: The arcaded Renaissance courtyard of the Palazzo della Cancelleria in Rome
        caption: The courtyard of the Palazzo della Cancelleria, Cardinal Ottoboni’s Roman residence.
      score:
        file: newsletter/st-peters-music-05-christmas-concerto-score.webp
        alt: First page of the printed score of Corelli’s Concerto VIII, Op. 6 No. 8, “Fatto per la notte di Natale”
        caption: Corelli, Concerto VIII, “Fatto per la notte di Natale”.
      corelli_cover:
        file: blog/corelli-christmas-concerto-abs-cover.webp
        alt: "Album cover: Arcangelo Corelli, Six Concerti Grossi Op. 6, “Christmas Concerto”, American Bach Soloists, Jeffrey Thomas"
      nave:
        file: blog/st-peters-music-06-nave-baldachin.webp
        alt: The marble nave of St Peter’s Basilica looking towards Bernini’s Baldachin, with a sculpted cherub in the foreground
        caption: The nave of St Peter’s Basilica, looking towards Bernini’s Baldachin.
    cta_heading: Let us plan your visit to St Peter’s
    cta_text: I can arrange a private guided visit of St Peter’s Basilica and the Vatican with an expert who knows its music as well as its art, and help you find a Mass, vespers or concert where you can hear the Cappella Giulia and Rome’s sacred music for yourself.
    cta_links:
      Help plan my trip →: /plan-your-trip/
      Check out all our Vatican tours: /vatican-tours
    newsletter_heading: Stay close to Italy
    newsletter_text: Join our newsletter for new stories, quieter visiting times and travel ideas. Once a month, no spam.
    body: |
      <div>It was early on a Sunday morning, and St Peter’s was almost empty. Then, from somewhere beyond the great bronze canopy, voices began: a choir singing Renaissance polyphony, the lines weaving in and out of each other and rising into Michelangelo’s dome. <strong>I had visited the basilica many times. That morning was the first time I really heard it.</strong></div>
      <h2>The forgotten dimension of St Peter’s</h2>
      <div><a href="/vatican-tours">St Peter’s Basilica</a> is one of the greatest artistic and architectural achievements in the world. Millions of visitors come to admire Michelangelo’s Pietà, Bernini’s magnificent Baldachin and the extraordinary dome. For years I guided clients through it with my eyes: the marble, the mosaics, the scale of it all. Yet there is another dimension to the history of this place that is often overlooked: its music.</div>
      <div>For centuries, music has played an essential role in the religious and ceremonial life of the Vatican. From the solemn chants of the Renaissance to the spectacular polyphonic compositions of the Baroque period, the musical tradition of St Peter’s reflects the artistic ambitions, spiritual aspirations and cultural influence of the papacy.</div>
      <div>Three composers help tell this story: Giovanni Pierluigi da Palestrina, Orazio Benevoli and Arcangelo Corelli. Although their careers were different, all three were part of the extraordinary musical world that made Rome one of Europe’s most important centres of music.</div>
      <h2>Start listening: three recordings</h2>
      <div>Each of these recordings brings one of our three composers to life – together they span almost two centuries of Roman music.</div>
      <ul>
        <li><strong><a href="#palestrina">Palestrina – <em>Missa Papae Marcelli</em></a></strong>: Renaissance sacred polyphony. Sistine Chapel Choir, Massimo Palombella (Deutsche Grammophon).</li>
        <li><strong><a href="#benevoli">Benevoli – <em>Missa Tu es Petrus</em></a></strong>: monumental polychoral music. I Fagiolini, The City Musick, Robert Hollingworth (CORO).</li>
        <li><strong><a href="#corelli">Corelli – Christmas Concerto, Op. 6 No. 8</a></strong>: Baroque instrumental music. American Bach Soloists, Jeffrey Thomas.</li>
      </ul>
      <h2>The Cappella Giulia: the musical heart of St Peter’s</h2>
      <div>To understand the musical history of St Peter’s, we must begin with the Cappella Giulia, the choir established in 1513 by Pope Julius II.</div>
      <div>Its principal responsibility was to provide music for the daily liturgical services in St Peter’s Basilica, as well as important religious celebrations. It was a distinct institution from the famous Cappella Sistina, the Pope’s personal choir, which performed during papal liturgies.</div>
      <div>The Cappella Giulia became an important centre of sacred music, employing professional singers and working with some of the greatest composers of the Renaissance and Baroque periods. Among its most distinguished musical directors were Palestrina and Benevoli.</div>
      <div>Their music transformed the experience of religious ceremonies, demonstrating how sound could become an essential part of the architectural and spiritual character of St Peter’s.</div>
      <h2 id="palestrina">Giovanni Pierluigi da Palestrina</h2>
      <div class="note">c. 1525–1594 · The master of Renaissance sacred music</div>
      <div>Palestrina is perhaps the most celebrated composer associated with the musical history of St Peter’s Basilica.</div>
      <div>Born in the town of Palestrina, near Rome, Giovanni Pierluigi moved to the Eternal City as a young musician. In 1551, Pope Julius III appointed him to the Cappella Giulia at St Peter’s, where he served as a teacher and musical director. He was only about 26 years old.</div>
      {{palestrina}}
      <div>His career subsequently took him to other important Roman churches, including St John Lateran and Santa Maria Maggiore. In 1571, however, he returned to St Peter’s, where he remained associated with the Cappella Giulia until his death in 1594.</div>
      <h3>Music and the Council of Trent</h3>
      <div>Palestrina lived during one of the most important periods in the history of the Catholic Church. The Council of Trent (1545–1563), held during the Catholic Reformation, addressed many aspects of religious practice, including the role of music in the liturgy.</div>
      <div>Some churchmen were concerned that elaborate polyphonic compositions could make religious texts difficult to understand. There was a desire to ensure that sacred music retained its spiritual character while allowing the words of the liturgy to remain intelligible.</div>
      <div>Palestrina became closely associated with the ideal of clear, balanced and beautifully structured sacred polyphony. His famous <em>Missa Papae Marcelli</em> is traditionally connected with the story that he helped save polyphonic music from prohibition. Although the story is not supported by firm historical evidence, it illustrates his lasting reputation as a master of sacred composition.</div>
      <h3>His final years at St Peter’s</h3>
      <div>Palestrina died in Rome on 2 February 1594. His funeral was celebrated at St Peter’s Basilica, where he was also buried. Although his original tomb has not survived in a clearly identifiable form, his musical legacy remains deeply connected with the Basilica.</div>
      <blockquote class="listening">{{palestrina_cover}}<strong>Recommended listening:</strong> <em>Missa Papae Marcelli</em>, particularly the Kyrie and Gloria – sung by the Sistine Chapel Choir under Massimo Palombella (Deutsche Grammophon).</blockquote>
      <h2 id="benevoli">Orazio Benevoli</h2>
      <div class="note">1605–1672 · The spectacular sound of Baroque St Peter’s</div>
      <div>More than a generation after Palestrina’s death, another Roman composer became one of the most important figures in the musical life of St Peter’s.</div>
      <div>Orazio Benevoli was born in Rome in 1605. In 1646, he was appointed Maestro di Cappella of the Cappella Giulia, a position he held until his death in 1672.</div>
      <div>If Palestrina represents the refined vocal polyphony of the Renaissance, Benevoli represents the grandeur and dramatic possibilities of Baroque sacred music.</div>
      <h3>The extraordinary technique of multiple choirs</h3>
      {{choirs}}
      <div>Benevoli became particularly famous for his use of <em>policoralità</em>, or polychoral composition.</div>
      <div>Instead of writing for one choir singing together, he composed music for several independent choirs, which could be positioned in different parts of a church. The groups could sing in alternation, answer one another and eventually combine in powerful musical passages.</div>
      <div>Imagine standing inside St Peter’s during a solemn seventeenth-century celebration. Voices coming from different directions would have filled the enormous interior, creating an extraordinary experience of sound and space.</div>
      <div>This approach was particularly suited to the monumental architecture of Baroque Rome, where music, sculpture, painting and architecture combined to create an impressive religious experience.</div>
      <div>One of Benevoli’s remarkable achievements was a twelve-choir Mass performed at Santa Maria sopra Minerva in Rome in 1650, involving approximately 150 musicians.</div>
      {{manuscript}}
      <blockquote class="listening">{{benevoli_cover}}<strong>Recommended listening:</strong> <em>Missa Tu es Petrus</em> – written for four choirs and based on Palestrina’s famous motet <em>Tu es Petrus</em>, it was probably intended for the newly completed St Peter’s: a beautiful musical bridge between our first two composers. Recorded for the first time by I Fagiolini and The City Musick under Robert Hollingworth (CORO).</blockquote>
      <h2 id="corelli">Arcangelo Corelli</h2>
      <div class="note">1653–1713 · The musical brilliance of Baroque Rome</div>
      {{corelli}}
      <div>While Palestrina and Benevoli were directly connected with the musical institution of St Peter’s, Arcangelo Corelli represents another important aspect of the Vatican’s cultural environment: the extraordinary musical life of Baroque Rome.</div>
      <div>Born in Fusignano in northern Italy in 1653, Corelli arrived in Rome during the 1670s and became one of Europe’s most celebrated violinists and composers.</div>
      <div>Unlike Palestrina and Benevoli, Corelli was not a director of the Cappella Giulia. His career developed primarily through the patronage of wealthy and influential members of Roman aristocracy and the Church. Among his most important patrons were Queen Christina of Sweden, Cardinal Benedetto Pamphili and Cardinal Pietro Ottoboni.</div>
      <h3>Cardinal Ottoboni and the musical world of the Vatican</h3>
      {{cancelleria}}
      <div>Cardinal Pietro Ottoboni was particularly important in Corelli’s career. A grand-nephew of Pope Alexander VIII, he was one of the leading patrons of art and music in Rome.</div>
      <div>His palace became an important centre of musical activity, hosting concerts and performances attended by members of the Roman aristocracy. Corelli performed there, directed musical events and helped establish Rome as one of Europe’s leading centres of instrumental music.</div>
      <div>His compositions were influential throughout Europe, particularly his violin sonatas and concerti grossi, in which a small group of solo instruments contrasts with a larger ensemble.</div>
      <div>Although Corelli did not hold an official position at St Peter’s, his career illustrates the close relationship between music, the Church and the powerful cardinals who shaped the cultural life of Baroque Rome.</div>
      <h3>The Christmas Concerto</h3>
      {{score}}
      <div>One of Corelli’s most beautiful compositions is his Concerto Grosso in G minor, Op. 6 No. 8, commonly known as the Christmas Concerto. Its full title includes the words <em>Fatto per la notte di Natale</em> – composed for Christmas Eve.</div>
      <div>The final movement, known as the Pastorale, evokes the peaceful atmosphere traditionally associated with the Nativity. It is one of the most celebrated examples of Baroque Christmas music and a beautiful reminder of the musical culture that flourished in Rome during the age of Bernini.</div>
      <blockquote class="listening">{{corelli_cover}}<strong>Recommended listening:</strong> Corelli’s Christmas Concerto, Op. 6 No. 8, especially the final Pastorale – performed by the American Bach Soloists under Jeffrey Thomas.</blockquote>
      <h2>Three composers, three musical worlds</h2>
      <div>The careers of these three composers illustrate the evolution of music in Rome over almost two centuries.</div>
      <ul>
        <li><strong>Palestrina</strong> – Renaissance vocal polyphony. Director of the Cappella Giulia. Start listening with <em>Missa Papae Marcelli</em>.</li>
        <li><strong>Benevoli</strong> – monumental polychoral sacred music. Director of the Cappella Giulia. Start listening with <em>Missa Tu es Petrus</em>.</li>
        <li><strong>Corelli</strong> – Baroque violin and orchestral music. Patronage of Roman cardinals. Start listening with the Christmas Concerto, Op. 6 No. 8.</li>
      </ul>
      <div>Palestrina represents the Renaissance ideal of balanced vocal polyphony, in which several voices combine with extraordinary precision and clarity.</div>
      <div>Benevoli expanded the possibilities of sacred music, using multiple choirs to create spectacular musical effects within the great churches of Rome.</div>
      <div>Corelli, meanwhile, helped establish Rome as one of Europe’s leading centres of instrumental music, supported by the patronage of powerful cardinals and aristocratic families.</div>
      <div>Their careers were different, but all three belonged to a city where music was an essential part of religious, artistic and social life.</div>
      <h2>The musical heritage of St Peter’s today</h2>
      <div>The musical tradition of St Peter’s Basilica has never disappeared.</div>
      <div>The Cappella Giulia continues to provide music for liturgical celebrations in the Basilica, preserving a tradition that began more than five centuries ago. Its repertoire includes Gregorian chant, Renaissance polyphony and compositions from later periods.</div>
      <div>For visitors, understanding this musical heritage adds another dimension to <a href="/tours/highlights-st-peters-basilica-dome-papal-tombs">the experience of St Peter’s</a>. Beyond Michelangelo’s Pietà, Bernini’s Baldachin and the magnificent dome, there is a history of music that helped shape the spiritual and artistic identity of the Vatican.</div>
      <div>The next time you enter St Peter’s Basilica, imagine the voices of Palestrina’s singers, the multiple choirs of Benevoli and the instrumental brilliance of Corelli’s Baroque Rome.</div>
      <h2>Planning tips: how to hear the music of St Peter’s</h2>
      <ul>
        <li><strong>Go to Mass.</strong> The most authentic way to hear the Cappella Giulia is at a sung liturgy in the basilica, typically on Sundays and major feast days. Check the current schedule before you go, and remember that Mass is a religious service, not a concert.</li>
        <li><strong>Arrive early.</strong> The basilica opens early in the morning, and the first hour is the quietest. Security queues build quickly after 9am.</li>
        <li><strong>Dress respectfully.</strong> Shoulders and knees must be covered to enter.</li>
        <li><strong>Listen at Christmas and Easter.</strong> The great feasts bring the richest music of the year, but also the biggest crowds and, for papal ceremonies, the need for free tickets requested in advance.</li>
        <li><strong>Look for concerts.</strong> Rome’s churches, and festivals of sacred music held in the basilicas, regularly programme Palestrina, polychoral music and Corelli. Ask us what is on during your stay.</li>
        <li><strong>Prepare with a playlist.</strong> Listen to the three recordings above before your visit. When you stand under the dome, you will hear them differently.</li>
        <li><strong>Visit the Cancelleria.</strong> The courtyard of <a href="/tours/rome-all-the-sights">Palazzo della Cancelleria</a>, Cardinal Ottoboni’s home, is a short walk from Campo de’ Fiori, and is a lovely place to imagine Corelli’s concerts.</li>
      </ul>
      {{nave}}
      <div><strong>You may discover that the history of St Peter’s is not only something to see. It is also something to hear.</strong></div>
  YAML

  FIELDS = %w[slug title excerpt meta_title meta_description region topics author_name author_role
              cta_heading cta_text cta_links newsletter_heading newsletter_text].freeze

  # Run in a transaction of its own, so the post can be re-dated after it commits (see the end of #up).
  disable_ddl_transaction!

  def up
    if Post.exists?(slug: SLUG)
      say "#{SLUG}: blog post already exists, skipped"
      return
    end

    post = transaction do
      Post.create!(**POST.slice(*FIELDS).symbolize_keys,
                   hero_image_alt: POST.dig("hero_image", "alt"), hero_image_caption: POST.dig("hero_image", "caption"),
                   body: body_with_images, published_at: Time.zone.parse(POST["published_at"].to_s), status: "published")
        .tap { _1.hero_image.attach(analyzed_blob(POST["hero_image"])) }
        .tap { retire_newsletter_article(_1) }
    end
    # Dated as first published, so the byline shows 16 November 2026 rather than "Updated" with today's date. After the
    # commit, because saving the rich text and hero photo touches the post again when the transaction commits.
    post.update_columns(created_at: post.published_at, updated_at: post.published_at)
    say "#{post.title}: added to the blog"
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
