# Eye for Italy, the monthly newsletter: each issue lists its stories, which are blog posts, the first one featured.
class CreateNewsletterIssues < ActiveRecord::Migration[8.1]
  def change
    create_table :newsletter_issues do |t|
      t.integer :number, null: false
      t.date :month, null: false
      t.string :status, null: false, default: "draft"
      t.date :featured_until
      t.timestamps
      t.index :number, unique: true
      t.check_constraint "status IN ('draft', 'published')", name: "newsletter_issues_status_valid"
    end

    create_table :newsletter_issue_stories do |t|
      t.references :newsletter_issue, null: false, foreign_key: true
      t.references :blog_post, null: false, foreign_key: true
      t.integer :position, null: false, default: 0
      t.string :title
      t.string :label
      t.text :summary
      t.timestamps
    end
  end
end
