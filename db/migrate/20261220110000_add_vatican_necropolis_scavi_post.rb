# Adds the "Beneath St. Peter's: a journey into the Vatican Necropolis" blog post (/blog/vatican-necropolis-scavi-tour),
# filed under Vatican City. The content is frozen here so later edits elsewhere can't change what this migration does.
# If the post already exists it is left alone. Photos live in app/assets/images/blog; in the body, {{name}} becomes an
# inline photo, uploaded as an Active Storage blob (its alt text in the blob's metadata) and embedded as an ActionText
# attachment with its caption. Each h2 has an id so search results and other pages can link straight to a section.
class AddVaticanNecropolisScaviPost < ActiveRecord::Migration[8.1]
  # The model as it was when this migration was written.
  class Post < ActiveRecord::Base
    self.table_name = "blog_posts"
    def self.polymorphic_name = "BlogPost"

    has_rich_text :body
    has_one_attached :hero_image
  end

  IMAGE_DIR = "app/assets/images/blog"

  POST = YAML.safe_load(<<~'YAML')
    slug: vatican-necropolis-scavi-tour
    title: "Beneath St. Peter's: a journey into the Vatican Necropolis"
    published_at: 2026-12-20 00:00
    excerpt: A Roman street of tombs lies beneath St. Peter's Basilica. The story of the Scavi, from Nero's circus to the Graffiti Wall and Peter's bones, and how to plan your visit.
    meta_title: "Scavi Tour: Vatican Necropolis & St. Peter's Tomb Guide"
    meta_description: Walk the Roman street of tombs beneath St. Peter's Basilica. History of the Scavi, the Graffiti Wall and Peter's bones, plus tips to book your tour.
    region: Vatican City
    topics: Archaeology, Planning ahead
    hero_image:
      file: vatican-necropolis-excavation-1940s.webp
      alt: Black-and-white photo of an excavator working by lamplight in a Roman tomb doorway in the Vatican Necropolis beneath St. Peter's Basilica, 1940s
      caption: Excavators at work in the necropolis beneath St. Peter's Basilica, sealed for 1,600 years until 1939.
    images:
      circus:
        file: vatican-circus-necropolis-reconstruction-corni.webp
        alt: Pen drawing reconstructing the Circus of Nero on the Vatican plain, with its obelisk and the hillside cemetery beside it, under the outline of today's St. Peter's Basilica
        caption: "The Vatican circus and the hillside cemetery beside it, with the outline of today's basilica. Reconstruction: Francesco Corni."
      castel:
        file: castel-sant-angelo-tiber-rome.webp
        alt: Castel Sant'Angelo, Hadrian's mausoleum, and the Ponte Sant'Angelo reflected in the Tiber in Rome
        caption: Hadrian's mausoleum, now Castel Sant'Angelo, a short walk from the Vatican.
      trophy:
        file: trophy-of-gaius-red-wall-reconstruction.webp
        alt: Illustrated reconstruction of the Trophy of Gaius, a small two-level shrine with columns, built against the Red Wall over St. Peter's grave
        caption: Reconstruction of the Trophy of Gaius against the Red Wall.
      old_basilica:
        file: old-st-peters-basilica-constantine.webp
        alt: Painting of the interior of Old St. Peter's, the five-aisled basilica built by Constantine, with its colonnades and timber roof
        caption: The five-aisled basilica Constantine raised over the tomb.
      baldachin:
        file: st-peters-basilica-baldachin-papal-altar.webp
        alt: Bernini's bronze Baldachin over the papal altar beneath Michelangelo's dome in St. Peter's Basilica
        caption: Bernini's Baldachin stands directly over the papal altar and the tomb.
      grottoes:
        file: vatican-grottoes-clementine-chapel.webp
        alt: White marble altar and pews in the Clementine Chapel in the Vatican Grottoes beneath St. Peter's Basilica
        caption: The Clementine Chapel in the Vatican Grottoes.
      caetennii:
        file: vatican-necropolis-tomb-of-the-caetennii.webp
        alt: Painted red interior of the Tomb of the Caetennii in the Vatican Necropolis, with arched niches and a carved marble altar
        caption: The Tomb of the Caetennii, one of the richest in the necropolis.
      graffiti:
        file: vatican-necropolis-graffiti-wall.webp
        alt: The Graffiti Wall in the Vatican Necropolis, its plaster covered in scratched inscriptions above a small cavity
        caption: The Graffiti Wall and its small cavity.
      guarducci:
        file: margherita-guarducci-graffiti-wall-photographs.webp
        alt: Archaeologist Margherita Guarducci at her desk studying photographs of the Graffiti Wall
        caption: Margherita Guarducci studying photographs of the Graffiti Wall.
      crucifixion:
        file: michelangelo-crucifixion-of-st-peter.webp
        alt: Detail of Michelangelo's fresco The Crucifixion of St. Peter, showing Peter nailed to an upside-down cross
        caption: Tradition says Peter asked to be crucified upside down.
      confessio:
        file: st-peters-confessio-above-tomb.webp
        alt: The sunken confessio ringed with oil lamps in front of the papal altar in St. Peter's Basilica, seen from above
        caption: The confessio, directly above the tomb.
    cta_heading: Let us plan your Scavi visit
    cta_text: Want to stand at the tomb of St. Peter without the stress of chasing tickets? Our certified Vatican guides lead small groups through the necropolis, and we can combine the Scavi with a full Vatican tour or our Colosseum, Roman Forum and Palatine Hill tour with the San Clemente excavations.
    cta_links:
      Book the Scavi tour →: /tours/necropolis-st-peters-tomb-skip-line-st-peters
      Check all our tours of Vatican City →: /vatican-tours
    newsletter_heading: Stay Close to Italy
    newsletter_text: A little inspiration from Italy, delivered monthly. Local stories, hidden corners and insider insights from the people who know Italy best.
    body: |
      <div>Most of the millions who visit <a href="/vatican-tours">St. Peter's Basilica</a> each year never learn that a second Rome lies under their feet. Beneath Michelangelo's dome runs a Roman street of tombs, sealed in the fourth century and rediscovered only in <strong>1939</strong>, and a <a href="/tours/necropolis-st-peters-tomb-skip-line-st-peters">Scavi tour</a> is the way to walk it. At its heart is a small patch of earth that Christians have honoured for almost two thousand years as <strong>the grave of St. Peter</strong>.</div>
      <div>This post walks through that story layer by layer, the way a Scavi tour does: from Nero's circus to Constantine's builders, from a pope's burial to a decade of secret digging, and finally to a scholar who claimed she could read the words "Peter is here" scratched into an ancient wall. Along the way, we explain what you will actually see underground and how to plan your visit.</div>
      <h2 id="what-the-scavi-are">What the Scavi are</h2>
      <div><em>Scavi</em> is simply Italian for "excavations." In Rome, though, the word has come to mean one place: the archaeological zone under St. Peter's Basilica, where a cemetery of the Roman imperial age survives beneath the church's floors.</div>
      <div>That cemetery, or necropolis, was in use from roughly the first to the early fourth century AD. It held the dead of ordinary Romans, freedmen and wealthier families, most of them pagan, with Christians appearing among them over time. Running through it is the spot that tradition identifies as the burial place of St. Peter.</div>
      <div>The Scavi are not a museum gallery. They are a cramped, humid, partly reconstructed archaeological site. What makes them extraordinary is the alignment: <strong>the high altar, the confessio, Constantine's monument and a simple first-century grave all stack on one vertical line</strong>. Visiting the Scavi means walking down through that line in time.</div>
      <h2 id="peter-in-rome-and-the-circus-of-nero">Peter in Rome and the Circus of Nero</h2>
      <div>According to early Christian tradition, Peter came to Rome and led the city's small Christian community, which is why the popes are counted as his successors and why he is remembered as Rome's first bishop. Tradition also holds that he was held for a time in the Mamertine Prison, the grim underground cell at the edge of the Roman Forum.</div>
      <div>His death is usually connected to the Great Fire of Rome in <strong>AD 64</strong>. Nero needed someone to blame, and the city's Christians became the target of a brutal persecution. Many historians place Peter's martyrdom in or soon after that year.</div>
      <div>Where he died matters for the story of the Scavi. Tradition sets his crucifixion in the circus on the Vatican plain, a racetrack begun under Caligula and associated above all with Nero. Its central spine was decorated with an Egyptian obelisk. That obelisk is still standing: it remained on its original site for more than 1,500 years until Pope Sixtus V moved it in <strong>1586</strong> to the middle of St. Peter's Square. When you cross the square, you pass a silent witness to the place where, by tradition, Peter died.</div>
      {{circus}}
      <h2 id="a-humble-grave-on-vatican-hill">A humble grave on Vatican Hill</h2>
      <div>In the first century the Vatican was not a holy hill but an unfashionable district across the Tiber, with gardens, the circus, and roads lined with tombs. Roman law forbade burial inside the city, so cemeteries spread along the highways outside it. Not far away, on the river bank, the emperor Hadrian would later build his own vast mausoleum, now Castel Sant'Angelo.</div>
      {{castel}}
      <div>Tradition says Peter's followers buried him nearby, on the southern slope of the Vatican Hill, in a plain earth grave. There was no marble and no inscription. Christians were a small and suspect minority, and a martyr's grave was something to protect, not advertise.</div>
      <h2 id="trophy-of-gaius">The Trophy of Gaius</h2>
      <div>About a century later, <strong>around AD 160</strong>, the community marked the spot more visibly. They built a modest shrine against a wall plastered in red: a niche framed by two small columns supporting a stone slab.</div>
      {{trophy}}
      <div>Archaeologists call it the <em>Trophy of Gaius</em>, after a Roman priest named Gaius who wrote around the year 200 that he could show visitors the "trophies" of the apostles: Peter on the Vatican and Paul on the road to Ostia. His words survive because the historian Eusebius of Caesarea quoted them. It is the earliest written evidence that Christians already honoured a specific place on the Vatican as Peter's tomb.</div>
      <h2 id="constantine-changes-everything">Constantine changes everything</h2>
      <div>For two and a half centuries the Trophy stood in a working cemetery. Then imperial politics turned upside down. In <strong>312</strong> Constantine defeated his rival Maxentius at the Battle of the Milvian Bridge, a victory he attributed to a vision of the Christian God. In <strong>313</strong> he and his co-emperor Licinius issued the Edict of Milan, which granted toleration to Christians and ended the age of persecution.</div>
      <div>Constantine became a lavish patron of the Church, sponsoring great basilicas including St. Peter's and St. Paul Outside the Walls. On the Vatican he faced an engineering nightmare. He wanted the altar directly above the Trophy, but the shrine sat on a steep hillside packed with tombs. His builders shifted <strong>more than 40,000 cubic metres of earth</strong>, cut into the slope, filled in the cemetery and levelled a vast platform.</div>
      {{old_basilica}}
      <div>The necropolis was buried, its tombs filled with soil and their upper parts sliced away. Ironically, this destruction is what preserved them. The Trophy was spared and enclosed in a marble casing, and for more than a thousand years later altars were built on top of one another directly over that same point.</div>
      <h2 id="todays-basilica-and-the-vatican-grottoes">Today's basilica and the Vatican Grottoes</h2>
      <div>By the Renaissance, Constantine's basilica was more than a thousand years old and structurally unsound. In <strong>1506</strong> Pope Julius II laid the foundation stone of a replacement, and over the next 120 years Bramante, Raphael, Michelangelo, Maderno and others shaped the church we know today. It was consecrated in <strong>1626</strong>.</div>
      <div>The builders kept faith with the old axis. Michelangelo's dome rises directly above the papal altar, and Bernini's bronze Baldachin frames it. In front is the <em>confessio</em>, the sunken space ringed by oil lamps that lets worshippers descend a little closer to the tomb below.</div>
      {{baldachin}}
      <div>The new floor was laid roughly three metres above the old one. The gap between the two levels became the <a href="/tours/highlights-st-peters-basilica-dome-papal-tombs">Vatican Grottoes</a>, which now hold the tombs of many popes and chapels including the Clementine Chapel, as close as any place of worship to the traditional grave. Most visitors pass through the Grottoes on their way out. Few realise that an entire Roman cemetery lies yet another level down.</div>
      {{grottoes}}
      <h2 id="1939-a-popes-burial-opens-a-door">1939: a pope's burial opens a door</h2>
      <div>The modern story begins with a funeral. Pius XI died in February 1939 and had asked to be buried in the Grottoes, near Peter's tomb. While workers were lowering the floor to make room, they broke through into an ancient structure below. It was clearly Roman, and clearly not empty.</div>
      <div>His successor, Pius XII, made a bold decision. Rather than seal the hole, he authorised a systematic excavation beneath the most sacred spot in Catholic Christianity. The work ran from <strong>1940 to 1949</strong>, largely through the Second World War, and was carried out with great discretion.</div>
      <div>The team was small: the Jesuit archaeologists Antonio Ferrua and Engelbert Kirschbaum, the archaeologist Enrico Josi and the architect Bruno Maria Apolloni Ghetti, under Monsignor Ludwig Kaas, head of the Fabbrica di San Pietro. Digging under a working church, they had to shore up the foundations of Michelangelo's building as they went.</div>
      <h2 id="walking-the-street-of-tombs">Walking the street of tombs</h2>
      <div>What the excavators found was astonishing: a Roman funerary street lined with <strong>22 funerary buildings and around 1,000 burials</strong>. Constantine's fill had preserved walls, doorways, inscriptions, stucco and frescoes in remarkable condition.</div>
      <div>Most of the mausoleums are family tombs, built like small brick houses with a front door and niches inside. They tell a story of changing customs:</div>
      <ul>
        <li><strong>Earlier burials</strong> are mainly cremations, with ashes placed in urns set into wall niches.</li>
        <li><strong>Later burials</strong> are inhumations, and the walls fill with arched recesses for sarcophagi.</li>
        <li><strong>Christian symbols</strong> appear gradually in a mostly pagan cemetery, which makes them all the more striking.</li>
      </ul>
      {{caetennii}}
      <div>One of the richest is the Tomb of the Caetennii, whose painted interior shows the comfort and taste of Rome's prosperous freedmen. In one small tomb nearby, a mosaic vault shows a figure driving a sun chariot, often read as one of the earliest images of Christ as the risen sun. On a tour, this is the most atmospheric part of the visit: you walk the ancient street itself, uphill toward Peter's grave, with the basilica's weight overhead.</div>
      <h2 id="the-empty-grave-and-the-graffiti-wall">The empty grave and the Graffiti Wall</h2>
      <div>At the top of the street the excavators reached the area beneath the high altar. There they found the remains of the Trophy of Gaius, built against the red-plastered wall, and beneath it a simple earth grave.</div>
      <blockquote>Then came the shock. The grave under the Trophy was empty.</blockquote>
      <div>Next to the Trophy stood a later supporting wall covered with graffiti: names, Christian symbols and prayers scratched by visitors over many years. Archaeologists named it the Graffiti Wall. Inside it was a small marble-lined cavity holding bones, traces of earth and fragments of fabric. Their origin was unclear, and in the confusion of the wartime dig they were removed and stored separately, a detail that would matter later.</div>
      {{graffiti}}
      <div>On <strong>23 December 1950</strong>, Pius XII announced to the world that the tomb of St. Peter had been found. He was careful, though: he confirmed the grave, but did not claim that its occupant's relics had been identified.</div>
      <h2 id="peter-is-here-margherita-guarducci">"Peter is here": Margherita Guarducci</h2>
      <div>The mystery found its detective in Margherita Guarducci, a distinguished Greek epigrapher and archaeologist. In the 1950s she began a painstaking study of the scratches on the Graffiti Wall. Where others saw a tangle of names, she argued she could read a coded Christian language of letters and symbols.</div>
      {{guarducci}}
      <div>Her most famous reading came from a fragment of the red wall beside the Trophy. On it, scratched in Greek, she identified the letters <strong>ΠΕΤΡ ΕΝΙ</strong>, which she read as <em>Petros eni</em>: "Peter is within" or "Peter is here."</div>
      <div>Guarducci then traced the bones taken from the Graffiti Wall years earlier. Her theory was that, when Constantine built his monument, Peter's remains were lifted from the earth grave, wrapped in precious cloth and placed in the niche for safekeeping. That would explain both the empty grave and the bones in the wall. Examination reported that they belonged to a single robust man, probably aged 60 to 70, with soil matching the grave and threads of purple and gold fabric.</div>
      <h2 id="controversy-and-where-things-stand-today">Controversy, and where things stand today</h2>
      <div>Guarducci's conclusions were never universally accepted. Members of the original team disputed both her readings and her account of how the bones were handled, and some archaeologists remain sceptical. Much of the debate turns on the chain of custody: the bones had been moved without full documentation.</div>
      <div>The Vatican, however, came down on her side. In <strong>June 1968</strong> Pope Paul VI announced that the relics of St. Peter had been identified in a way the Church could consider convincing. In <strong>2019</strong> Pope Francis said the bones could reasonably be regarded as Peter's, and gave nine small fragments to Ecumenical Patriarch Bartholomew as a gesture of unity.</div>
      {{crucifixion}}
      <div>One detail continues to intrigue visitors: the bones of the feet are missing. Some connect this to the tradition that Peter was crucified upside down, suggesting the body may have been cut from the cross at the ankles. It remains a hypothesis. Today the bones rest in transparent containers inside the Graffiti Wall, where Scavi visitors can glimpse them at the end of the tour.</div>
      <h2 id="planning-your-visit">Planning your visit</h2>
      <div>The Scavi are one of the most restricted sites in Rome. Access is limited to small guided groups, because the passages are narrow, the air is humid and the ancient surfaces are fragile.</div>
      <ul>
        <li><strong>Book well in advance.</strong> Daily capacity is very small and places often go weeks or months ahead. Have several dates in mind.</li>
        <li><strong>Expect age and dress requirements.</strong> Minimum-age rules have traditionally applied, and shoulders and knees should be covered. Confirm current rules when you book.</li>
        <li><strong>Be comfortable underground.</strong> Stairs, low ceilings and warm, close air make it a poor fit for claustrophobia or limited mobility.</li>
        <li><strong>No photos.</strong> Photography is not allowed in the necropolis, so come ready to look rather than record.</li>
        <li><strong>Arrive early.</strong> Tours start on time and late arrivals may lose their place.</li>
      </ul>
      <div>When you climb back into the basilica, stand at the confessio and look down. Knowing what lies directly below, from Constantine's marble casing to the humble grave on the hillside, transforms the view.</div>
      {{confessio}}
      <h2 id="why-the-scavi-stay-with-you">Why the Scavi stay with you</h2>
      <div>Upstairs, St. Peter's overwhelms with scale and splendour. Downstairs, the story shrinks to human size: family tombs with names over the doors, a red wall scratched by anxious visitors, and a small, empty patch of earth that a whole civilisation chose to build upon. You do not need to settle the debate over the bones to feel the weight of the place.</div>
  YAML

  FIELDS = %w[slug title excerpt meta_title meta_description region topics cta_heading cta_text cta_links
              newsletter_heading newsletter_text].freeze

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
