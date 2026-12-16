# A description of each post's hero photo, for the alt text on its list page card. Fills in the posts live today;
# posts that don't exist in this database are skipped.
class AddHeroImageAltToPosts < ActiveRecord::Migration[8.1]
  TABLES = %i[blog_posts travel_tips newsletter_articles].freeze

  ALTS = {
    blog_posts: { "papal-audience-tickets" => "The Pope waving from the popemobile as it passes through the crowd at a general audience" },
    travel_tips: {
      "how-to-meet-the-pope-in-rome" => "The Pope waving from the popemobile in front of St Peter's Basilica",
      "visiting-the-vatican" => "St Peter's Square seen from the dome of St Peter's Basilica",
      "pompeii-and-amalfi-coast-day-trip-from-rome" => "The ruins of Pompeii with Mount Vesuvius behind",
      "things-not-to-do-when-eating-in-italy" => "A café in Italy"
    }
  }.freeze

  def up
    TABLES.each { add_column _1, :hero_image_alt, :string }

    ALTS.each do |table, alts|
      alts.each do |slug, alt|
        execute(ActiveRecord::Base.sanitize_sql([ "UPDATE #{table} SET hero_image_alt = ? WHERE slug = ?", alt, slug ]))
        say "#{slug}: #{alt}"
      end
    end
  end

  def down
    keeping_blog_post_guides { TABLES.each { remove_column _1, :hero_image_alt } }
  end

  private

  # SQLite drops and rebuilds travel_tips to remove a column, and blog_posts' foreign key (on_delete: :nullify) then
  # empties every post's link to its guide. Put the links back afterwards.
  def keeping_blog_post_guides
    links = select_rows("SELECT id, travel_tip_id FROM blog_posts WHERE travel_tip_id IS NOT NULL")
    yield
    links.each { |id, guide| execute("UPDATE blog_posts SET travel_tip_id = #{Integer(guide)} WHERE id = #{Integer(id)}") }
  end
end
