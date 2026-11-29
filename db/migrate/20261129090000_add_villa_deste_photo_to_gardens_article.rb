# Adds a photo of the Fountain of Neptune and the Fountain of the Organ at Villa d'Este under the "Villa d’Este, Tivoli"
# heading of the "Gardens Fit for Popes and Cardinals" newsletter article. The image is uploaded as an Active Storage
# blob and embedded as an ActionText attachment with its caption, like the article's other inline photos. Left alone if
# the article isn't in this database, the heading can't be found, or the photo is already there.
class AddVillaDestePhotoToGardensArticle < ActiveRecord::Migration[8.1]
  # The model as it was when this migration was written.
  class Article < ActiveRecord::Base
    self.table_name = "newsletter_articles"
    def self.polymorphic_name = "NewsletterArticle"

    has_rich_text :body
  end

  ARTICLE_SLUG = "gardens-fit-for-popes-and-cardinals"
  IMAGE_DIR = "app/assets/images/newsletter"
  FILE = "papal-gardens-04-villa-deste-fountain-of-neptune.webp"
  CAPTION = "The Fountain of Neptune and the Fountain of the Organ at Villa d’Este, Tivoli"
  HEADING = %r{<h2>[^<]*Villa d(?:’|&rsquo;|&#8217;)Este, Tivoli[^<]*</h2>}
  ATTACHMENT = %r{\s*<action-text-attachment[^>]*filename="#{Regexp.escape(FILE)}"[^>]*>.*?</action-text-attachment>}m

  def up
    article = Article.find_by(slug: ARTICLE_SLUG) or return say("#{ARTICLE_SLUG}: article not found, skipped")
    html = article.body.body.to_html

    return say("#{FILE}: already in the article, skipped") if html.include?(%(filename="#{FILE}"))
    return say("Villa d’Este heading not found, skipped") unless html.match?(HEADING)

    article.update!(body: html.sub(HEADING) { "#{Regexp.last_match(0)}\n#{attachment_html}" })
    say "#{FILE}: added under the Villa d’Este heading"
  end

  def down
    article = Article.find_by(slug: ARTICLE_SLUG) or return
    html = article.body.body.to_html
    return unless html.match?(ATTACHMENT)

    article.update!(body: html.sub(ATTACHMENT, ""))
    ActiveStorage::Blob.unattached.where(filename: FILE).find_each(&:purge)
  end

  private

  def attachment_html
    blob = ActiveStorage::Blob.create_and_upload!(
      io: Rails.root.join(IMAGE_DIR, FILE).open, filename: FILE, content_type: "image/webp"
    )
    %(<action-text-attachment sgid="#{blob.attachable_sgid}" content-type="image/webp" ) +
      %(filename="#{ERB::Util.h(FILE)}" caption="#{ERB::Util.h(CAPTION)}"></action-text-attachment>)
  end
end
