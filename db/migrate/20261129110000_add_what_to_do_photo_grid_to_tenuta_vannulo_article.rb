# Adds a 2×2 grid of square photos (stretching the curd, buffalo-milk gelato, the farm museum, the farmhouse and
# garden), with no captions, under the "What to Do There" heading of the Tenuta Vannulo newsletter article. Built the
# same way as the grid under the Quick Guide heading: an ActionText attachment gallery, as Avo's rich text editor
# saves it. Left alone if the article isn't in this database, the heading can't be found, or the photos are already there.
class AddWhatToDoPhotoGridToTenutaVannuloArticle < ActiveRecord::Migration[8.1]
  # The model as it was when this migration was written.
  class Article < ActiveRecord::Base
    self.table_name = "newsletter_articles"
    def self.polymorphic_name = "NewsletterArticle"

    has_rich_text :body
  end

  ARTICLE_SLUG = "tenuta-vannulo-best-buffalo-mozzarella"
  IMAGE_DIR = "app/assets/images/newsletter"
  PHOTOS = %w[
    tenuta-vannulo-05-stretching-the-curd.webp
    tenuta-vannulo-06-buffalo-milk-gelato.webp
    tenuta-vannulo-07-farm-museum.webp
    tenuta-vannulo-08-farmhouse-and-garden.webp
  ].freeze
  HEADING = %r{<h2>[^<]*What to Do There[^<]*</h2>}
  GALLERY = %r{\s*<div>\s*<action-text-attachment[^>]*filename="#{Regexp.escape(PHOTOS.first)}".*?</div>}m

  def up
    article = Article.find_by(slug: ARTICLE_SLUG) or return say("#{ARTICLE_SLUG}: article not found, skipped")
    html = article.body.body.to_html

    return say("photo grid already in the article, skipped") if html.include?(%(filename="#{PHOTOS.first}"))
    return say("What to Do There heading not found, skipped") unless html.match?(HEADING)

    article.update!(body: html.sub(HEADING) { "#{Regexp.last_match(0)}\n#{gallery_html}" })
    say "#{PHOTOS.size} photos: added as a grid under the What to Do There heading"
  end

  def down
    article = Article.find_by(slug: ARTICLE_SLUG) or return
    html = article.body.body.to_html
    return unless html.match?(GALLERY)

    article.update!(body: html.sub(GALLERY, ""))
    ActiveStorage::Blob.unattached.where(filename: PHOTOS).find_each(&:purge)
  end

  private

  def gallery_html
    attachments = PHOTOS.map do |file|
      blob = ActiveStorage::Blob.create_and_upload!(
        io: Rails.root.join(IMAGE_DIR, file).open, filename: file, content_type: "image/webp"
      )
      %(<action-text-attachment sgid="#{blob.attachable_sgid}" content-type="image/webp" presentation="gallery" ) +
        %(filename="#{ERB::Util.h(file)}"></action-text-attachment>)
    end
    "<div>#{attachments.join}</div>"
  end
end
