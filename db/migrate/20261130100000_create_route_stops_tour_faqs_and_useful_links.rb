# Three optional content blocks on the tour page: the route timeline, FAQs and useful links.
class CreateRouteStopsTourFaqsAndUsefulLinks < ActiveRecord::Migration[8.1]
  def change
    create_table :route_stops do |t|
      t.references :tour, null: false, foreign_key: true, index: false
      t.string :title, null: false
      t.text :body
      t.integer :position, null: false, default: 0
      t.timestamps
      t.index [ :tour_id, :position ]
    end

    create_table :tour_faqs do |t|
      t.references :tour, null: false, foreign_key: true, index: false
      t.string :question, null: false
      t.text :answer
      t.integer :position, null: false, default: 0
      t.timestamps
      t.index [ :tour_id, :position ]
    end

    create_table :useful_links do |t|
      t.references :tour, null: false, foreign_key: true, index: false
      t.string :label, null: false
      t.string :url, null: false
      t.integer :position, null: false, default: 0
      t.timestamps
      t.index [ :tour_id, :position ]
    end
  end
end
