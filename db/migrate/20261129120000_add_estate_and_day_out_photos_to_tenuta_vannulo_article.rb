# Adds more photos to the Tenuta Vannulo newsletter article, with no captions: a single full-width photo of the estate
# under the "Tenuta Vannulo: the Farm That Wrote Its Own Rules" heading, and a 2×2 grid of square photos (the Cilento
# coast, a Paestum colonnade, the Tomb of the Diver, a Paestum temple) under "Make a Day of It". The images are uploaded
# as Active Storage blobs and embedded as ActionText attachments, the grid as an attachment gallery, which is the markup
# Avo's rich text editor saves. Each insert is left alone if the article isn't in this database, its heading can't be
# found, or its photos are already there.
class AddEstateAndDayOutPhotosToTenutaVannuloArticle < ActiveRecord::Migration[8.1]
  # The model as it was when this migration was written.
  class Article < ActiveRecord::Base
    self.table_name = "newsletter_articles"
    def self.polymorphic_name = "NewsletterArticle"

    has_rich_text :body
  end

  ARTICLE_SLUG = "tenuta-vannulo-best-buffalo-mozzarella"
  IMAGE_DIR = "app/assets/images/newsletter"
  INSERTS = [
    {
      heading: %r{<h2>[^<]*Tenuta Vannulo: the Farm That Wrote Its Own Rules[^<]*</h2>},
      photos: %w[tenuta-vannulo-09-the-estate.webp],
      gallery: false
    },
    {
      heading: %r{<h2>[^<]*Make a Day of It[^<]*</h2>},
      photos: %w[
        tenuta-vannulo-10-cilento-coast.webp
        tenuta-vannulo-11-paestum-colonnade.webp
        tenuta-vannulo-12-tomb-of-the-diver.webp
        tenuta-vannulo-13-paestum-temple.webp
      ],
      gallery: true
    }
  ].freeze

  def up
    article = Article.find_by(slug: ARTICLE_SLUG) or return say("#{ARTICLE_SLUG}: article not found, skipped")
    html = article.body.body.to_html

    INSERTS.each do |insert|
      first = insert[:photos].first
      next say("#{first}: already in the article, skipped") if html.include?(%(filename="#{first}"))
      next say("#{insert[:heading].source}: heading not found, skipped") unless html.match?(insert[:heading])

      html = html.sub(insert[:heading]) { "#{Regexp.last_match(0)}\n#{photos_html(insert)}" }
      say "#{insert[:photos].size} photo(s): added"
    end

    article.update!(body: html)
  end

  def down
    article = Article.find_by(slug: ARTICLE_SLUG) or return
    html = article.body.body.to_html

    INSERTS.each { |insert| html = html.sub(removal_pattern(insert), "") }
    article.update!(body: html)
    ActiveStorage::Blob.unattached.where(filename: INSERTS.flat_map { |insert| insert[:photos] }).find_each(&:purge)
  end

  private

  def photos_html(insert)
    attachments = insert[:photos].map do |file|
      blob = ActiveStorage::Blob.create_and_upload!(
        io: Rails.root.join(IMAGE_DIR, file).open, filename: file, content_type: "image/webp"
      )
      %(<action-text-attachment sgid="#{blob.attachable_sgid}" content-type="image/webp" ) +
        (insert[:gallery] ? %(presentation="gallery" ) : "") +
        %(filename="#{ERB::Util.h(file)}"></action-text-attachment>)
    end
    insert[:gallery] ? "<div>#{attachments.join}</div>" : attachments.join
  end

  def removal_pattern(insert)
    file = Regexp.escape(insert[:photos].first)
    if insert[:gallery]
      %r{\s*<div>\s*<action-text-attachment[^>]*filename="#{file}".*?</div>}m
    else
      %r{\s*<action-text-attachment[^>]*filename="#{file}"[^>]*>.*?</action-text-attachment>}m
    end
  end
end
