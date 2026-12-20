# A blog post's byline: who wrote it ("Bianca Foscari") and who they are ("a licensed guide in Venice"). Shown under
# the title and given to Google as the article's author. Posts without one are by the company.
class AddAuthorToBlogPosts < ActiveRecord::Migration[8.1]
  def change
    add_column :blog_posts, :author_name, :string
    add_column :blog_posts, :author_role, :string
  end
end
