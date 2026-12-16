# Rewrites the "Papal Audience Tickets" blog post for the redesigned blog post page: a new title, story, hero photo
# and inline photos, FAQs, a call to action and a footnote. The content is frozen here so later edits elsewhere can't
# change what this migration does. Skipped where the post doesn't exist in this database. Photos live in
# app/assets/images/blog; in the body, a line {{name}} becomes an inline photo, uploaded as an Active Storage blob
# (its alt text in the blob's metadata) and embedded as an ActionText attachment with its caption.
class RedesignPapalAudienceTicketsPost < ActiveRecord::Migration[8.1]
  # The model as it was when this migration was written.
  class Post < ActiveRecord::Base
    self.table_name = "blog_posts"
    def self.polymorphic_name = "BlogPost"

    has_rich_text :body
    has_one_attached :hero_image
  end

  IMAGE_DIR = "app/assets/images/blog"

  POST = YAML.safe_load(<<~'YAML')
    slug: papal-audience-tickets
    title: "Papal audience tickets: free, but you need one"
    region: Vatican City
    topics: Papal audience, Planning ahead
    hero_image:
      file: papal-audience-tickets-st-peters-square.webp
      alt: Rows of chairs set up in St. Peter's Square for a papal audience in Vatican City
      caption: St. Peter's Square, where the Wednesday General Audience is held for most of the year.
    images:
      pope:
        file: pope-greeting-crowd-st-peters-square.webp
        alt: The Pope waving to pilgrims from the popemobile in St. Peter's Square during a general audience
        caption: About 90 minutes, including the popemobile ride through the square.
      bronze_door:
        file: swiss-guards-vatican-bronze-door.webp
        alt: Swiss Guards in striped uniforms at the Bronze Door entrance of the Vatican
        caption: Tickets are collected at the Bronze Door, on the right side of the colonnade.
    faqs:
      Are tickets free?: Yes. Tickets issued by the Prefecture of the Papal Household are always free.
      How far ahead should I request?: As soon as your travel dates are fixed. A few weeks is enough for most Wednesdays; for Christmas, Easter or large groups, request several months ahead.
      Can I get tickets on the day?: Spare tickets are sometimes handed out on Wednesday morning, but it isn't guaranteed.
      Do children need tickets?: Yes. Include every person in your group in the request.
      What if the audience is cancelled?: The tickets become invalid. If you're still in Rome, the Sunday Angelus at noon is an alternative that needs no ticket.
    cta_heading: Let us handle your papal audience tickets
    cta_text: Skip the paperwork. We request and collect your tickets, deliver them to your hotel, and a local assistant meets you on audience morning to guide you through security. Prefer it fully private? Our VIP service adds an on-site concierge and private transport to the Vatican.
    cta_links:
      Book tickets & assistance: /tours/audience-tickets-assistance-on-site
      See the VIP private service: /contact
    footnote: We are independent and not affiliated with the Holy See. Tickets are free; our fee covers assistance only. Audience dates can change, so check the official Papal Household calendar before you travel.
    body: |
      <div>Every Wednesday the Pope meets pilgrims and visitors in St. Peter's Square. Tickets are <strong>always free</strong>, but you need one to enter the seated area, and getting it means a request in advance and a pickup in Rome. Here's how to do it yourself, or let us handle it for you.</div>
      <h2>Save the time: Wednesdays, around 10:00 a.m.</h2>
      <div>The General Audience usually starts <strong>around 10:00 a.m. and lasts about 90 minutes</strong>, including the Pope's ride through the crowd in the popemobile. It takes place in <strong>St. Peter's Square</strong>, or in the <strong>Paul VI Audience Hall</strong> in winter and in bad weather.</div>
      <div>Audiences are cancelled during papal travel and pause for part of the summer, and the calendar is only published a few weeks ahead, so always check your Wednesday before you plan around it.</div>
      {{pope}}
      <h2>What your ticket gets you</h2>
      <ul>
        <li><strong>Entry to a sector.</strong> The ticket gives access to the seated or standing sectors of the Wednesday General Audience.</li>
        <li><strong>Not a reserved seat.</strong> Places are first come, first served within your sector, so arriving early matters.</li>
        <li><strong>Not a personal greeting.</strong> Greetings are reserved for specific groups, such as newlyweds and the sick, and are arranged separately.</li>
      </ul>
      <h2>How to request tickets</h2>
      <ol>
        <li><strong>Confirm your Wednesday.</strong> Check that an audience is scheduled on your date: the calendar is published only a few weeks ahead.</li>
        <li><strong>Send the request form.</strong> Write to the Prefecture of the Papal Household with the date, number of people and your contact details. Request early: demand peaks at Christmas, Easter and major anniversaries.</li>
        <li><strong>Keep your confirmation.</strong> It tells you when and where to pick up the tickets. Keep it on your phone or printed.</li>
      </ol>
      <h2>Collecting your tickets</h2>
      <ul>
        <li><strong>Where:</strong> usually at the Bronze Door (Portone di Bronzo), on the right side of St. Peter's colonnade, guarded by the Swiss Guard.</li>
        <li><strong>When:</strong> usually Tuesday afternoon, and sometimes early Wednesday morning. Follow the times in your confirmation, as they can change.</li>
        <li><strong>What to bring:</strong> your confirmation and ID. Expect a queue, and collect for the whole group at once.</li>
      </ul>
      {{bronze_door}}
      <h2>Mistakes to avoid</h2>
      <ul>
        <li><strong>Paying for tickets.</strong> Admission is free. Be wary of street sellers or sites charging for “official tickets”.</li>
        <li><strong>Requesting too late,</strong> especially for large groups before Christmas or Easter.</li>
        <li><strong>Not rechecking the schedule</strong> in the week of your trip.</li>
        <li><strong>Arriving at 9:30.</strong> Security opens around 7:00–7:30 a.m., and the best spots along the popemobile route fill early.</li>
        <li><strong>Ignoring the dress code.</strong> Cover shoulders and knees.</li>
      </ul>
  YAML

  def up
    post = Post.find_by(slug: POST["slug"])
    return say "#{POST["slug"]}: not found, skipped" unless post

    post.update!(**POST.slice("title", "region", "topics", "faqs", "cta_heading", "cta_text", "cta_links", "footnote").symbolize_keys,
                 hero_image_alt: POST.dig("hero_image", "alt"), hero_image_caption: POST.dig("hero_image", "caption"),
                 body: body_with_images)
    post.hero_image.attach(analyzed_blob(POST["hero_image"]))
    say "#{post.title}: redesigned"
  end

  def down
    raise ActiveRecord::IrreversibleMigration, "the post's earlier story isn't kept; restore it from a backup"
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
