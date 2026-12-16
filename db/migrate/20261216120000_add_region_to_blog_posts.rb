# Files each blog post under a region, for the region filter on /blog, as the Travel Advisor's guides are. Posts that
# don't exist in this database are skipped.
class AddRegionToBlogPosts < ActiveRecord::Migration[8.1]
  REGIONS = { "papal-audience-tickets" => "Vatican City" }.freeze

  def up
    add_column :blog_posts, :region, :string
    add_index :blog_posts, :region

    REGIONS.each do |slug, region|
      execute(ActiveRecord::Base.sanitize_sql([ "UPDATE blog_posts SET region = ? WHERE slug = ?", region, slug ]))
      say "#{slug}: #{region}"
    end
  end

  def down
    remove_column :blog_posts, :region
  end
end
