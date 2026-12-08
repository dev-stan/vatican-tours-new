# "Plan your visit" on the tour page: travel tips and blog posts picked for each tour in the admin.
class CreatePlanningArticles < ActiveRecord::Migration[8.1]
  def change
    create_table :planning_articles do |t|
      t.references :tour, null: false, foreign_key: true
      t.references :article, polymorphic: true, null: false
      t.integer :position, null: false, default: 0
      t.timestamps
    end
  end
end
