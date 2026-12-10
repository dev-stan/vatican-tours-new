class RemoveSourceFromReviews < ActiveRecord::Migration[8.1]
  def change
    remove_column :reviews, :source, :string
  end
end
