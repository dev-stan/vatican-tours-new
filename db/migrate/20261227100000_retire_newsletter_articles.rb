# The newsletter is now a monthly issue whose stories are blog posts (newsletter_issues), so newsletter articles go.
# "In Search of Italy's Best Mozzarella: A Pilgrimage to Tenuta Vannulo", story 06 of the first issue, moves to the
# blog first (/blog/tenuta-vannulo-best-buffalo-mozzarella, filed under Naples, Pompeii and Amalfi Coast, by Pasquale
# Izzo): its body, photos, tour-page links and booking buttons are handed over as they are. Every other newsletter
# article is deleted with its photos, tour-page links and booking buttons, and the table is dropped. Old newsletter
# addresses redirect (config/routes.rb).
class RetireNewsletterArticles < ActiveRecord::Migration[8.1]
  # Each step commits straight away, so the move to the blog stands even if a later step fails.
  disable_ddl_transaction!

  # The models as they were when this migration was written.
  class Post < ActiveRecord::Base
    self.table_name = "blog_posts"
    def self.polymorphic_name = "BlogPost"
  end

  class Article < ActiveRecord::Base
    self.table_name = "newsletter_articles"
    def self.polymorphic_name = "NewsletterArticle"
  end

  class PlanningArticle < ActiveRecord::Base
    self.table_name = "planning_articles"
  end

  class PromotedTour < ActiveRecord::Base
    self.table_name = "promoted_tours"
  end

  MOVED_SLUG = "tenuta-vannulo-best-buffalo-mozzarella"
  MOVED = {
    region: "Naples, Pompeii and Amalfi Coast",
    topics: "Food & wine, Farms",
    author_name: "Pasquale Izzo",
    hero_image_alt: "Fresh buffalo mozzarella at Tenuta Vannulo, the organic family farm near Paestum"
  }.freeze

  def up
    return say("newsletter_articles: already gone") unless table_exists?(:newsletter_articles)

    move_to_blog(Article.find_by(slug: MOVED_SLUG))

    delete_articles
    drop_table :newsletter_articles
  end

  def down
    raise ActiveRecord::IrreversibleMigration, "the newsletter articles were deleted; restore them from a backup"
  end

  private

  # Rows are deleted rather than destroyed: destroying their rich text and photos would load NewsletterArticle, which
  # is gone. Photos no longer attached anywhere are purged from storage.
  def delete_articles
    ids = Article.pluck(:id)
    PlanningArticle.where(article_type: "NewsletterArticle", article_id: ids).delete_all
    PromotedTour.where(post_type: "NewsletterArticle", post_id: ids).delete_all

    rich_texts = ActionText::RichText.where(record_type: "NewsletterArticle")
    attachments = ActiveStorage::Attachment.where(record_type: "NewsletterArticle")
                                           .or(ActiveStorage::Attachment.where(record_type: "ActionText::RichText", record_id: rich_texts.select(:id)))
    blob_ids = attachments.pluck(:blob_id)
    attachments.delete_all
    rich_texts.delete_all
    ActiveStorage::Blob.where(id: blob_ids).where.missing(:attachments).find_each(&:purge_later)

    Article.pluck(:slug).each { say "#{_1}: newsletter article deleted" }
    Article.delete_all
  end

  # Copies the article into a blog post, then repoints its body, hero photo, tour-page links and booking buttons at it.
  def move_to_blog(article)
    return say("#{MOVED_SLUG}: no newsletter article to move") unless article
    return say("#{MOVED_SLUG}: blog post already exists, skipped") if Post.exists?(slug: MOVED_SLUG)

    post = Post.create!(**article.attributes.slice(*%w[title slug status published_at excerpt meta_title meta_description
                                                         created_at updated_at]).symbolize_keys, **MOVED)
    from = { record_type: "NewsletterArticle", record_id: article.id }
    to = { record_type: "BlogPost", record_id: post.id }
    ActionText::RichText.where(**from, name: "body").update_all(to)
    ActiveStorage::Attachment.where(**from, name: "hero_image").update_all(to)
    PlanningArticle.where(article_type: "NewsletterArticle", article_id: article.id)
                   .update_all(article_type: "BlogPost", article_id: post.id)
    PromotedTour.where(post_type: "NewsletterArticle", post_id: article.id)
                .update_all(post_type: "BlogPost", post_id: post.id)
    say "#{MOVED_SLUG}: moved to the blog"
  end
end
