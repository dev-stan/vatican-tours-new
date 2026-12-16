# Gives "How to Meet the Pope in Rome" its new hero photo: Pope Leo XIV waving from the popemobile, St Peter's behind.
# Skipped where the guide doesn't exist in this database.
class ReplaceMeetThePopeHeroImage < ActiveRecord::Migration[8.1]
  SLUG = "how-to-meet-the-pope-in-rome"
  NEW_IMAGE = [ "app/assets/images/travel-tips", "meet-the-pope-hero-popemobile.webp" ].freeze
  OLD_IMAGE = [ "app/assets/images/tours", "pope-leo-popemobile.webp" ].freeze

  def up = attach(*NEW_IMAGE)
  def down = attach(*OLD_IMAGE)

  private

  def attach(dir, file)
    guide = TravelTip.find_by(slug: SLUG)
    return say "#{SLUG}: not found, skipped" unless guide

    guide.hero_image.attach(io: Rails.root.join(dir, file).open, filename: file, content_type: "image/webp")
    say "#{guide.title}: hero image #{file}"
  end
end
