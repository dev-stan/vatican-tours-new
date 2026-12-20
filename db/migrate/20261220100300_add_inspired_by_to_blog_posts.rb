# A line under a blog post's byline crediting what it grew out of, e.g. "This post was inspired by <a href="…">an
# article published by BBC Travel</a>." It may hold a link; the page keeps only links and emphasis.
class AddInspiredByToBlogPosts < ActiveRecord::Migration[8.1]
  def change
    add_column :blog_posts, :inspired_by, :text
  end
end
