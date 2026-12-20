# Adds "Magnifico 1492: Lorenzo de’ Medici’s Lost Collection Comes Home to Palazzo Pitti" (/blog/magnifico-1492-palazzo-pitti-lorenzo-medici),
# filed under Tuscany, by Peter Zalewski. A guide to the Uffizi's winter exhibition at Palazzo Pitti (3 December 2026 –
# 1 March 2027), Lorenzo's life, the reunited Battle of San Romano, a visitor facts table, a one-day Medici walk and sources.
#
# SEO notes applied: meta title and description, a descriptive hero alt (the hero is the LCP image; the page already
# gives it fetchpriority, a srcset and a 1200×630 og:image crop), an id on every section heading with a table of
# contents of jump links, the panel list and the walk as real <ol>s, internal links to /florence-tours, the Uffizi and
# Vasari Corridor tours and /plan-your-trip/, and sources as normal followed links. Still open before go-live:
# - Image rights. The exhibition shots are probably Uffizi press images and need their credit (e.g. "Photo: Gallerie
#   degli Uffizi") in the footnote; commercial use of images of works in Italian state museums can need the museum's
#   authorisation.
# - The profile detail (lorenzo-de-medici-young-profile-detail): confirm the artwork and add its title and artist.
# - The death mask (194 px) and the Palazzo Pitti front (565 px) are too small: swap in images at least 1500 px wide.
# - Sources: the AP story is linked through its KSL.com syndication (no ABC News copy found); Destination Florence and
#   The New York Times are listed without links until their URLs are confirmed.
# - After 1 March 2027 add a "This exhibition has closed" note at the top; keep the URL live.
#
# The content is frozen here so later edits elsewhere can't change what this migration does. If the post already
# exists it is left alone. Photos live in app/assets/images/blog; in the body, {{name}} becomes an inline photo,
# uploaded as an Active Storage blob (its alt text in the blob's metadata) and embedded as an ActionText attachment
# with its caption.
class AddMagnifico1492Post < ActiveRecord::Migration[8.1]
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

  IMAGE_DIR = "app/assets/images/blog"

  POST = YAML.safe_load(<<~'YAML')
    slug: magnifico-1492-palazzo-pitti-lorenzo-medici
    title: "Magnifico 1492: Lorenzo de’ Medici’s Lost Collection Comes Home to Palazzo Pitti"
    published_at: 2026-12-18 00:00
    excerpt: "Magnifico 1492 reunites Lorenzo de’ Medici’s scattered collection at Palazzo Pitti until 1 March 2027. What to see, his story, tickets and a one-day Medici walk in Florence."
    meta_title: "Magnifico 1492: Lorenzo de’ Medici Exhibition at Palazzo Pitti"
    meta_description: "Lorenzo de’ Medici’s scattered art collection is reunited at Palazzo Pitti in Magnifico 1492. What to see, tickets, his story and a one-day Medici walk."
    region: Tuscany
    topics: Art & exhibitions, History
    author_name: Peter Zalewski
    author_role: CEO, Vatican Tours Inc
    hero_image:
      file: lorenzo-de-medici-portrait-vasari-detail.webp
      alt: "Detail of Giorgio Vasari’s portrait of Lorenzo de’ Medici in a blue robe, beside an antique vase inscribed VIRTUTUM OMNIUM VAS"
      caption: "For three months only, Magnifico 1492 brings the Magnificent’s scattered treasures back under one roof at Palazzo Pitti."
    images:
      parents:
        file: magnifico-1492-lorenzo-parents-room.webp
        alt: "Red-walled exhibition room at Magnifico 1492 with a marble bust of Piero de’ Medici, a portrait of Lucrezia Tornabuoni and painted curved panels"
        caption: "Lorenzo’s parents in the exhibition: a marble bust of his father, Piero “the Gouty”, and a portrait of his mother, Lucrezia Tornabuoni."
      profile:
        file: lorenzo-de-medici-young-profile-detail.webp
        alt: "Painted detail of a young Lorenzo de’ Medici in profile, with dark curly hair and a red and black tunic"
        caption: Lorenzo as a young man, in profile (detail).
      centaurs:
        file: michelangelo-battle-of-the-centaurs.webp
        alt: "Michelangelo’s marble relief the Battle of the Centaurs, a crowd of struggling nude figures, against a purple wall"
        caption: "Michelangelo’s Battle of the Centaurs, carved while he was still a teenager living in Lorenzo’s household."
      palazzo_medici:
        file: palazzo-medici-riccardi-via-cavour.webp
        alt: Palazzo Medici Riccardi in Florence, a rusticated stone Renaissance palace on the corner of Via Cavour
        caption: "Palazzo Medici Riccardi on today’s Via Cavour: the house whose rooms the exhibition rebuilds."
      garden_hall:
        file: magnifico-1492-orange-trees-courtyard-hall.webp
        alt: Frescoed hall at Palazzo Pitti with potted orange trees, a marble fountain and an antique statue in the Magnifico 1492 exhibition
        caption: "Orange trees, a marble fountain and antique statues turn one frescoed hall at Pitti into an echo of the Medici palace’s courtyard and garden."
      san_romano:
        file: magnifico-1492-battle-of-san-romano-reunited.webp
        alt: "Paolo Uccello’s three Battle of San Romano panels hanging side by side in a darkened room at Palazzo Pitti"
        caption: "Together again for the first time since 1816: Uccello’s three San Romano panels, lent by London, Paris and Florence."
      adoration:
        file: botticelli-adoration-of-the-magi-uffizi.webp
        alt: "Botticelli’s Adoration of the Magi, with members of the Medici family among the kings and courtiers around the Virgin and Child"
        caption: "Botticelli’s Adoration of the Magi. Cosimo the Elder kneels before the Child as the eldest king. The young man with the sword on the far left is usually identified as Lorenzo, and the figure in the orange cloak on the right as Botticelli himself."
      fountain_hall:
        file: magnifico-1492-treasury-grand-dukes-fountain-hall.webp
        alt: Frescoed hall of the Treasury of the Grand Dukes at Palazzo Pitti with a marble fountain, an antique statue and paintings on green walls
        caption: A frescoed hall of the Treasury of the Grand Dukes, painted in the 1630s with scenes celebrating Lorenzo as patron of the arts. A marble fountain and antique sculpture evoke the courtyard and garden of the Medici palace.
      death_mask:
        file: lorenzo-de-medici-death-mask.webp
        alt: "Plaster death mask of Lorenzo de’ Medici in a dark frame"
        caption: "The plaster cast of Lorenzo’s face, taken on his deathbed in 1492."
      devotional:
        file: magnifico-1492-devotional-paintings-room.webp
        alt: Dark blue exhibition room with three lit devotional paintings, including a Filippo Lippi Madonna and a Rogier van der Weyden Entombment
        caption: "Devotional paintings from the Medici house, including Filippo Lippi’s Madonna and Child with angels (left) and a Flemish Entombment by Rogier van der Weyden (right)."
      pitti:
        file: palazzo-pitti-facade-florence.webp
        alt: The rusticated stone front of Palazzo Pitti in Florence, with visitors crossing the sloping piazza
        caption: Palazzo Pitti, home of the Medici grand dukes and, this winter, of the Magnifico 1492 exhibition.
      gozzoli:
        file: benozzo-gozzoli-procession-of-the-magi.webp
        alt: "Benozzo Gozzoli’s fresco of the Procession of the Magi, with riders in red hats on white horses in a rocky landscape"
        caption: "Benozzo Gozzoli’s Procession of the Magi in the chapel of Palazzo Medici Riccardi (stop 2), where members of the family and their circle ride in the train."
    cta_heading: Let us plan your Medici day in Florence
    cta_text: We can arrange your Magnifico 1492 visit, a private guide for Palazzo Pitti and the Medici sites, and build the walk above around your dates, from San Marco in the morning to the death mask at the end of the day.
    cta_links:
      Help plan my trip →: /plan-your-trip/
      Check all our tours and experiences in Florence →: /florence-tours
    newsletter_heading: Stay Close to Italy
    newsletter_text: A little inspiration from Italy, delivered monthly. Local stories, hidden corners and insider insights from the people who know Italy best.
    footnote: 'Opening hours and prices can change: check the <a href="https://www.uffizi.it/en">Uffizi Galleries website</a> before you go.'
    body: |
      <div>Imagine walking into the home of the most powerful man in Renaissance Florence on the day he died. The paintings still hang on the walls. The gems sit in their cabinets. <strong>The books lie open in the study.</strong></div>
      <div class="toc"><strong>In this article</strong><ol>
        <li><a href="#a-palace-reassembled">A palace reassembled</a></li>
        <li><a href="#who-was-lorenzo-the-magnificent">Who was Lorenzo the Magnificent?</a></li>
        <li><a href="#the-man-behind-the-legend">The man behind the legend</a></li>
        <li><a href="#reading-a-dead-mans-inventory">Reading a dead man’s inventory</a></li>
        <li><a href="#battle-of-san-romano">The Battle of San Romano, whole again</a></li>
        <li><a href="#treasures-from-the-via-larga-palace">Treasures from the Via Larga palace</a></li>
        <li><a href="#a-walk-through-the-rooms">A walk through the rooms</a></li>
        <li><a href="#art-as-moral-and-political-capital">Art as moral and political capital</a></li>
        <li><a href="#how-the-collection-was-scattered">How the collection was scattered</a></li>
        <li><a href="#planning-your-visit">Planning your visit</a></li>
        <li><a href="#final-thoughts">Final thoughts</a></li>
        <li><a href="#medici-walking-tour">A one-day Medici walking tour</a></li>
        <li><a href="#sources">Sources</a></li>
      </ol></div>
      <h2 id="a-palace-reassembled">A palace reassembled, five centuries later</h2>
      <div>That is the premise of <em>Magnifico 1492</em>, the winter exhibition at Palazzo Pitti that runs until 1 March 2027. It is one of the most ambitious reconstructions an Italian museum has attempted in years.</div>
      <div>The show gathers more than 100 objects once owned by Lorenzo de’ Medici, remembered as Lorenzo il Magnifico. There are panel paintings, sculptures, antique cameos, coins, vases, maps and illuminated manuscripts. Many left Florence centuries ago and now belong to museums in Paris, London and New York. For three months they are back together, arranged as closely as scholars can manage to the way they stood in the Medici house on Via Larga in the spring of 1492.</div>
      <div>The headline is impossible to miss. Paolo Uccello’s three-panel <em>Battle of San Romano</em>, split between the <a href="/tours/uffizi-masterpieces-small-group">Uffizi</a>, the Louvre and the National Gallery in London, hangs as one ensemble for the first time since 1816. That alone would justify a trip. Yet the real achievement is cumulative: a sense of how one man’s collection worked as a statement of taste, faith, learning and power.</div>
      <div>The Uffizi Galleries organised the exhibition. Their director, Simone Verde, curated it with Maria Sframeli. Verde presents it as a way into Italian Humanism through a single person and a single house. Below, I walk through what you will see, why it matters, and how to <a href="/plan-your-trip/">plan your visit</a>.</div>
      <h2 id="who-was-lorenzo-the-magnificent">Who was Lorenzo the Magnificent?</h2>
      <div>Lorenzo was born in 1449 into a banking family that already dominated Florentine politics without ever wearing a crown. His grandfather, Cosimo the Elder, built the Medici fortune and its web of patronage. His father, Piero, added to the art collection during a short, sickly stewardship. When Piero died in 1469, Lorenzo, barely twenty, became Florence’s unofficial ruler. He held that position until his death at 43 in April 1492.</div>
      {{parents}}
      <div>His years in charge were rarely calm. In 1478 the Pazzi conspiracy, backed by rival bankers and papal interests, attacked the two Medici brothers during Mass in the cathedral. Lorenzo escaped with a wound; his younger brother Giuliano was killed. War with the papacy and Naples followed, and Lorenzo ended it through risky personal diplomacy. Through the 1480s he was seen as the man who kept Italy’s states in balance.</div>
      <div>His fame, though, rests mainly on culture. Lorenzo wrote poetry in Tuscan, hosted the philosophers of the Platonic revival and kept artists close. Botticelli worked for his circle. A teenage Michelangelo lived in the Medici household and drew from the family’s antique sculpture. The curators argue that the collection was central to this reputation: it is what turned Lorenzo into the patron of legend.</div>
      <div>The year in the title carries double weight. 1492 is when Lorenzo died, and also when Columbus reached the Americas, a date often treated as the hinge between the medieval and modern worlds. For the Medici it marked the beginning of the end of their first period of rule. Within two years the family had been driven out and its possessions scattered.</div>
      <h2 id="the-man-behind-the-legend">The man behind the legend</h2>
      <div>Lorenzo did not look magnificent. Contemporaries described him as plain: average height, a broad frame on short legs, dark hair, a flattened nose, weak eyes and a harsh voice. His friend and biographer Niccolò Valori admitted he was homely, but said he carried himself with dignity. People who met him tended to remember the charm and the conversation, not the face.</div>
      {{profile}}
      <div><strong>A political marriage.</strong> In 1469 he married Clarice Orsini, daughter of a great Roman noble family, in a match his mother, Lucrezia Tornabuoni, helped arrange. That same year Florence staged a lavish joust, which Lorenzo won; his lady of the tournament was Lucrezia Donati, the muse of his courtly love poems. Clarice, proud and devout, never quite warmed to Florence’s freethinking circle, but the couple had ten children. They included Piero, who would lose Florence in 1494; Giovanni, the future Pope Leo X; and Giuliano, later Duke of Nemours. Clarice died in 1488, four years before her husband.</div>
      <div><strong>Two men in one.</strong> At home Lorenzo was strikingly informal. Machiavelli, writing a generation later, recorded that he often joined in his children’s games, enjoyed witty and sharp-tongued company, and had a weakness for women. To Machiavelli he seemed to hold two nearly opposite natures: the pleasure-seeker and the grave statesman.</div>
      <div><strong>The poet.</strong> His verse shows both sides. He wrote love sonnets, comic rustic poems and songs for Carnival processions. The most famous, the <em>Song of Bacchus</em>, opens with lines Italian schoolchildren still learn:</div>
      <blockquote>Quant’è bella giovinezza,<br>che si fugge tuttavia!<br>chi vuol esser lieto, sia:<br>di doman non c’è certezza.</blockquote>
      <div>Roughly: how lovely youth is, yet how fast it flies; if you want to be happy, be happy now, for nothing about tomorrow is certain.</div>
      <div><strong>Nerve under pressure.</strong> During the Pazzi attack of 1478 he was cut on the neck. Friends, including the poet Poliziano, shielded him and hurried him into the cathedral sacristy behind its heavy bronze doors. A year later, with Florence losing a war against the pope and Naples, he travelled to Naples on his own to negotiate with King Ferrante, a ruler with a reputation for dealing harshly with guests. He stayed for months, close to a hostage, and came home with peace.</div>
      <div><strong>The missing tooth.</strong> A favourite story involves the young Michelangelo. According to Vasari, Lorenzo found the teenager carving a marble faun in the Medici sculpture garden and teased him that an old faun would never have a full set of teeth. Michelangelo promptly chipped one out. Amused, Lorenzo took him into his household, where he lived for about three years and ate at the family table.</div>
      {{centaurs}}
      <div><strong>A poor banker.</strong> Lorenzo had little of his grandfather’s head for business. Branch managers made bad loans, several branches failed, and he lost much of his private fortune. He borrowed heavily from the city and, by most accounts, drew on public and trust funds.</div>
      <div><strong>An early death.</strong> Like his father, nicknamed “the Gouty”, he suffered from gout and severe pain in his last years. He died at the family villa of Careggi on 8 April 1492, aged 43. A popular legend claims the friar Savonarola refused him absolution on his deathbed; letters from witnesses describe a peaceful death, and historians largely reject the tale. Days earlier, lightning had struck the top of the cathedral, which Florentines read as an omen of the troubles to come.</div>
      <h2 id="reading-a-dead-mans-inventory">Reading a dead man’s inventory</h2>
      <div>The whole exhibition rests on a document. After Lorenzo died, officials listed the contents of the Via Larga palace room by room, noting what each space held and what it was worth. The original is lost, but a copy made in 1512 survives in the State Archives of Florence. It is one of the richest records of a Renaissance household anywhere.</div>
      {{palazzo_medici}}
      <div>Inventories like this are maddening to work with. Descriptions are short, artists are rarely named, and similar objects appear under different labels. The appraisers cared about resale value, not art history. Matching a line in the ledger to a surviving object can take years.</div>
      <div>Maria Sframeli did that matching. Beyond the 1492 inventory, she transcribed sales lists from 1494, when the family’s goods were being sold off. Those lists let the team follow objects as they left the palace. She has called the process major detective work, aimed at rebuilding the inventory’s groupings as faithfully as possible.</div>
      <div>The result shapes how you move through the show. Instead of grouping works by artist, medium or date, the curators follow the palace itself. Objects that shared a room in 1492 share a room again. The route is meant to feel like a walk through the Palazzo Medici, which still stands on what is now Via Cavour and is known today as Palazzo Medici-Riccardi.</div>
      {{garden_hall}}
      <div>This approach explains some surprises. Important panels hang at the height they hung in Lorenzo’s rooms, not at modern eye level. Paintings sit beside coins and gems, because that is how the house mixed them. And the inventory’s values are taken seriously: in 1492 an ancient carved gem was often valued far higher than a painting by a living master.</div>
      <h2 id="battle-of-san-romano">The Battle of San Romano, whole again</h2>
      {{san_romano}}
      <div>Paolo Uccello painted <em>The Battle of San Romano</em> as three large panels. They record a clash of 1432 in which Florentine troops defeated the Sienese. A banker, Lionardo Bartolini Salimbeni, commissioned them in 1438 for his own house. Lorenzo bought them in 1484 and installed them in a ground-floor bedchamber of the palace.</div>
      <div>The set was broken up in the 19th century. London’s National Gallery acquired its panel in 1857, and the Louvre followed in 1863. Only one stayed in Florence, at the Uffizi. Since 1816 the three had not shared a wall.</div>
      <div>At Pitti they do. Reading left to right:</div>
      <ol>
        <li><em>Niccolò da Tolentino Leading the Florentine Troops</em>, from the National Gallery, London.</li>
        <li><em>The Counterattack of Micheletto da Cotignola</em>, from the Louvre, Paris.</li>
        <li><em>The Unhorsing of Bernardino della Ciarda</em>, from the Uffizi, Florence.</li>
      </ol>
      <div>Bringing them together took three years of negotiation. In return, Florence lent the National Gallery two paintings by Piero della Francesca. The reunion has also helped scholars settle the long-debated order of the panels.</div>
      <div>The hanging follows the inventory. In the Medici bedroom the panels sat about two metres off the floor, and at Pitti they hang at the same height. You look up into the battle as a Medici guest would have, and Uccello’s steep perspective suddenly makes sense. He was obsessed with foreshortening, and the broken lances scattered on the ground work almost like gridlines drawing your eye into depth.</div>
      <div>Side by side, the panels also show their separate histories. The Louvre panel is largely unrestored, darker and softer in tone. The London and Florence panels were cleaned in different eras, under different ideas of what restoration should do. Seeing them together is a lesson in how conservation shapes what we believe a painting looks like.</div>
      <div>What does the cycle say? It celebrates Florentine power, and by extension the city Lorenzo steered. Hung in his house, it reminded every visitor that Medici Florence was a military force as well as a marketplace.</div>
      <h2 id="treasures-from-the-via-larga-palace">Treasures from the Via Larga palace</h2>
      <div>Uccello draws the crowds, but the smaller pieces carry much of the show’s meaning.</div>
      <div><strong>The Spiritello.</strong> A small gilded sprite, attributed to a sculptor in Donatello’s orbit, once stood in the fountain of the palace courtyard. Anyone entering the Medici house would have passed it. It now belongs to the Metropolitan Museum of Art in New York and has crossed the Atlantic for the show. Some listings credit it to Donatello himself; the curators prefer the more cautious attribution.</div>
      <div><strong>Petrarch’s <em>Trionfi</em>.</strong> Lorenzo commissioned an illuminated manuscript of Petrarch’s <em>Triumphs</em>, the cycle of poems on Love, Chastity, Death, Fame, Time and Eternity. He kept it in his study among his most guarded possessions. It comes on loan from the Bibliothèque nationale de France in Paris. The choice is telling: Lorenzo wrote verse in the Tuscan vernacular, and Petrarch was his model.</div>
      <div><strong>The Farnese Cup.</strong> Few objects carry more legend. This carved stone bowl from ancient Egypt has long been linked to Cleopatra and is said to have belonged to the emperor Augustus. In Lorenzo’s day, gems and hardstones like this were among the most prized items a collector could own. He had his name carved into many of his gems, a mark that still identifies pieces from his collection.</div>
      <div><strong>Botticelli’s <em>Adoration of the Magi</em>.</strong> Here Cosimo the Elder, Lorenzo’s grandfather, appears as one of the three kings, and Lorenzo stands among their followers. It is a family portrait dressed as a sacred scene, and it shows how Medici identity was woven into religious images.</div>
      {{adoration}}
      <div><strong>Coins, cameos, vases, maps and manuscripts.</strong> Cases of ancient coins and engraved gems sit alongside vases, books and maps. Each reflects a strand of Humanist curiosity: recovering antiquity, studying nature, measuring the world.</div>
      <div>Loans come from many Italian and international museums. That breadth matters, because Lorenzo’s collection was never just “art” in the modern sense. It was a cabinet of the world.</div>
      <h2 id="a-walk-through-the-rooms">A walk through the rooms</h2>
      <div>The exhibition fills the Treasury of the Grand Dukes (Tesoro dei Granduchi) on Palazzo Pitti’s ground floor and mezzanine. Among its rooms is one named for Lorenzo il Magnifico, a fitting setting for a show about his house.</div>
      {{fountain_hall}}
      <div>As you move through, the spaces echo the main rooms of the Via Larga palace. You pass from public ground-floor chambers, where visitors were received and impressed, to more private spaces. In the study, Lorenzo kept his gems, vases and manuscripts. Objects here were handled, shown to chosen guests and discussed, not simply displayed. It is where the collection feels most personal.</div>
      <div>One stop is a guest bedroom that once held a large world map. Verde reads that map as a message to visitors: through their bank and their diplomacy, the Medici had reach across the known world. In the year Columbus sailed west, a map on a bedroom wall was a statement of ambition.</div>
      <div>The ending is quiet and affecting. The final room holds a plaster cast of Lorenzo’s face, taken on his deathbed. After the gold, gems and battle scenes, you meet the man himself: heavy-featured, famously unhandsome, and only 43. It is a reminder that this carefully built collection outlived its owner by barely two years.</div>
      {{death_mask}}
      <h2 id="art-as-moral-and-political-capital">Art as moral and political capital</h2>
      <div>One of the show’s most interesting arguments is about why Lorenzo collected at all. Verde contends that 15th-century collectors did not prize objects mainly for their beauty. They prized them for their moral qualities: what an object said about virtue, learning and piety.</div>
      <div>That changes how you read the rooms. An antique cameo was not decoration; it was a link to the ancient virtues Humanists admired. A relic or a devotional panel testified to spiritual standing. An exotic object signalled wide horizons and refined curiosity. Together, art, rarities and relics demonstrated that their owner deserved the worldly power he held.</div>
      {{devotional}}
      <div>This mattered especially for the Medici. They were bankers, not nobles, and their authority in a nominal republic was informal. Lorenzo held no princely title. Culture filled that gap. A house full of masterpieces, ancient gems and learned books told diplomats, rivals and citizens that this family was fit to lead.</div>
      <div>The same logic ran through later generations. Cosimo I de’ Medici, a descendant who became Duke of Florence and later Grand Duke of Tuscany, used art openly to display wealth and political power. This winter, a small five-object exhibition at the Wallace Collection in London explores exactly that theme. It makes a natural companion for anyone following the Medici story across Europe.</div>
      <div>Seen this way, <em>Magnifico 1492</em> is not only about beautiful things. It is about how images and objects built legitimacy, a question that still feels very current.</div>
      <h2 id="how-the-collection-was-scattered">How the collection was scattered</h2>
      <div>The collection came apart quickly. Lorenzo died in April 1492, and his son Piero lacked his father’s political skill. In 1494, as the French king Charles VIII marched into Italy, Piero gave in to his demands and Florence expelled the family. Within two years of Lorenzo’s death the Medici bank had collapsed. The palace’s treasures were stolen, sold or seized to pay debts.</div>
      <div>The 1494 sales lists that Sframeli transcribed record that process in detail. Objects that had defined the Medici image passed to other Florentine houses and, in time, to collections across Europe. Some pieces were recovered after the Medici returned to power in 1512, the same year the surviving copy of the inventory was made. Many never came back.</div>
      <div>Over the following centuries, inheritance, war and the 19th-century art market carried still more abroad. That is how one Florentine battle painting came to be divided among three countries, and how a courtyard sprite ended up in Manhattan.</div>
      <div>The exhibition does not pretend to reverse this. The loans go home in March. For a few months, though, it offers something rarer than any single masterpiece: the collection as a whole, understood as one person’s world.</div>
      <h2 id="planning-your-visit">Planning your visit</h2>
      {{pitti}}
      <table class="facts"><tbody>
        <tr><th scope="row">Exhibition</th><td><em>Magnifico 1492</em></td></tr>
        <tr><th scope="row">Dates</th><td>3 December 2026 – 1 March 2027</td></tr>
        <tr><th scope="row">Venue</th><td>Treasury of the Grand Dukes (Tesoro dei Granduchi), Palazzo Pitti, Florence</td></tr>
        <tr><th scope="row">Opening hours</th><td>Tuesday to Sunday, 8:15–18:30</td></tr>
        <tr><th scope="row">Full ticket</th><td>€18</td></tr>
        <tr><th scope="row">Free entry</th><td>Available for eligible visitors; check the <a href="https://www.uffizi.it/en" target="_blank" rel="noopener">Uffizi Galleries website</a></td></tr>
        <tr><th scope="row">Accessibility</th><td>Ground floor accessible, with small thresholds (1–3 cm) and a slight slope in room 4; mezzanine not accessible to wheelchair users or people with reduced mobility</td></tr>
      </tbody></table>
      <h2 id="final-thoughts">Final thoughts</h2>
      <div>The best exhibitions change what you thought you knew. <em>Magnifico 1492</em> does it by setting aside the usual museum logic of artist, school and date. It hands you an inventory and asks you to imagine a home.</div>
      <div>That sounds modest, but the effect is striking. Uccello’s battle becomes furniture for a bedroom. A courtyard sprite becomes the first thing a guest saw. A Petrarch manuscript becomes a private treasure rather than a catalogue entry. You come away understanding Lorenzo less as a myth and more as a man who chose, arranged and lived among these things.</div>
      <div>It is also a feat of diplomacy. Persuading the Louvre, the National Gallery, the Met and the Bibliothèque nationale to part with prized works took years. The reward is a reunion that may not happen again for generations.</div>
      <div>If you are in <a href="/florence-tours">Florence</a> this winter, set aside a morning for Palazzo Pitti. Walk the rooms slowly, look up at the battle, and finish face to face with Lorenzo’s death mask. Few shows make five centuries feel so short.</div>
      <h2 id="medici-walking-tour">Follow the Medici: a one-day walking tour</h2>
      <div>This walk traces the family’s story through the city in roughly chronological order and ends at <em>Magnifico 1492</em>, so you see Lorenzo’s world on the streets before you meet his collection. Everything is on foot, and the longest stretch is the 15-minute walk across the Arno.</div>
      <div><strong>Best days:</strong> Tuesday, Friday or Saturday. Palazzo Pitti and the Medici Chapels are closed on Mondays, Palazzo Medici Riccardi on Wednesdays and San Lorenzo on Sundays. On Thursdays, Palazzo Vecchio closes at 2 PM.</div>
      {{gozzoli}}
      <ol>
        <li><strong>8:30 – Museo di San Marco.</strong> Cosimo the Elder paid to rebuild this friary and kept a private cell here for retreat. Fra Angelico’s frescoes fill the monks’ cells. Go at opening, because it closes at 1:50 PM.</li>
        <li><strong>9:45 – Palazzo Medici Riccardi.</strong> This is Lorenzo’s house, the one the exhibition reconstructs. Picture the Uccello panels in a ground-floor room and the sprite in the courtyard fountain. Don’t miss Benozzo Gozzoli’s Magi Chapel, where the family rides in procession.</li>
        <li><strong>11:00 – San Lorenzo and the Medici Chapels.</strong> The family parish church holds Brunelleschi’s Old Sacristy and Cosimo the Elder’s grave. Next door, Michelangelo’s New Sacristy is where Lorenzo himself is buried.</li>
        <li><strong>12:30 – Lunch at Mercato Centrale.</strong> The market is a few steps from San Lorenzo and quick enough to keep you on schedule.</li>
        <li><strong>13:45 – The Duomo.</strong> Stop outside, or step in if the queue allows. In 1478 the Pazzi conspirators attacked Lorenzo and Giuliano here during Mass.</li>
        <li><strong>14:15 – Piazza della Signoria and Palazzo Vecchio.</strong> Florence’s town hall became the ducal home of Cosimo I. If time is short, see the courtyard and the Salone dei Cinquecento.</li>
        <li><strong>15:15 – Uffizi and Ponte Vecchio.</strong> Walk past the Uffizi, built as Cosimo I’s offices, and cross the Ponte Vecchio. Look up at the <a href="/tours/vip-uffizi-and-vasari-corridor">Vasari Corridor</a>, the family’s private passage linking the town hall to Pitti.</li>
        <li><strong>15:45 – Palazzo Pitti: <em>Magnifico 1492</em>.</strong> Finish in the Treasury of the Grand Dukes with Lorenzo’s reunited collection, ending face to face with his death mask. The museum closes at 18:30, so allow about two hours.</li>
      </ol>
      <div>Opening hours change with seasons and holidays, so check each site’s website before you go and book the exhibition in advance.</div>
      <h2 id="sources">Sources</h2>
      <ul>
        <li><a href="https://www.ksl.com/article/51649582/florence-exhibition-reunites-a-prized-triptych-from-the-medici-dynasty" target="_blank" rel="noopener">Florence exhibition reunites a prized triptych from the Medici dynasty</a>, Associated Press via KSL.com</li>
        <li><a href="https://www.smithsonianmag.com/smart-news/after-his-death-in-1492-lorenzo-de-medici-art-collection-was-scattered-across-the-world-this-florence-exhibition-is-bringing-it-back-together-for-the-first-time-in-centuries-180989980/" target="_blank" rel="noopener">After his death in 1492, Lorenzo de’ Medici’s art collection was scattered across the world</a>, Smithsonian Magazine</li>
        <li>Magnificent 1492: Medici art collection at Palazzo Pitti, Destination Florence</li>
        <li>Magnifico 1492 at Palazzo Pitti, The New York Times, December 15, 2026</li>
        <li><a href="https://en.wikipedia.org/wiki/Lorenzo_de%27_Medici" target="_blank" rel="noopener">Lorenzo de’ Medici</a>, Wikipedia</li>
        <li><a href="https://sourcebooks.web.fordham.edu/source/machiavelli-histflo-lorenzo.asp" target="_blank" rel="noopener">Machiavelli on Lorenzo de’ Medici, from the <em>History of Florence</em></a>, Fordham Medieval Sourcebook</li>
      </ul>
  YAML

  FIELDS = %w[slug title excerpt meta_title meta_description region topics author_name author_role
              cta_heading cta_text cta_links newsletter_heading newsletter_text footnote].freeze

  def up
    if Post.exists?(slug: POST["slug"])
      say "#{POST["slug"]}: already exists, skipped"
      return
    end

    post = Post.create!(**POST.slice(*FIELDS).symbolize_keys,
                        hero_image_alt: POST.dig("hero_image", "alt"), hero_image_caption: POST.dig("hero_image", "caption"),
                        body: body_with_images, published_at: Time.zone.parse(POST["published_at"].to_s), status: "published")
    post.hero_image.attach(analyzed_blob(POST["hero_image"]))
    # Dated the day it went out, so the page doesn't show it as updated since.
    post.update_columns(created_at: post.published_at, updated_at: post.published_at)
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
