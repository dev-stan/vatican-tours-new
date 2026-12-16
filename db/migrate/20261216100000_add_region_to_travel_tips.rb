# Files each Travel Advisor guide under a region, for the region filter on /travel-tips. Guides about Italy as a whole
# keep none. Guides that don't exist in this database are skipped.
class AddRegionToTravelTips < ActiveRecord::Migration[8.1]
  REGIONS = {
    "how-to-meet-the-pope-in-rome" => "Vatican City",
    "visiting-the-vatican" => "Vatican City",
    "pompeii-and-amalfi-coast-day-trip-from-rome" => "Rome Day Trips"
  }.freeze

  def up
    add_column :travel_tips, :region, :string
    add_index :travel_tips, :region

    REGIONS.each do |slug, region|
      execute(ActiveRecord::Base.sanitize_sql([ "UPDATE travel_tips SET region = ? WHERE slug = ?", region, slug ]))
      say "#{slug}: #{region}"
    end
  end

  def down
    keeping_blog_post_guides { remove_column :travel_tips, :region }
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
