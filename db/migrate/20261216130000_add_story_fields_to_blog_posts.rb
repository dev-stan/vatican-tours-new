# What the redesigned blog post page shows around the story: topics beside the region above the title, a caption under
# the hero photo, FAQs, a call-to-action box with its buttons, the newsletter box's own heading and text, and a
# footnote. FAQs and buttons are ordered hashes: question => answer, and label => URL (the first button is the main one).
class AddStoryFieldsToBlogPosts < ActiveRecord::Migration[8.1]
  def change
    change_table :blog_posts, bulk: true do |t|
      t.string :topics
      t.string :hero_image_caption
      t.json :faqs, null: false, default: {}
      t.string :cta_heading
      t.text :cta_text
      t.json :cta_links, null: false, default: {}
      t.string :newsletter_heading
      t.text :newsletter_text
      t.text :footnote
    end
  end
end
