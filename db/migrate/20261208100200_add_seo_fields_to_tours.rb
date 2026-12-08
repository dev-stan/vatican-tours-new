# Search snippet and photo alt text for the tour page.
class AddSeoFieldsToTours < ActiveRecord::Migration[8.1]
  def change
    add_column :tours, :meta_title, :string
    add_column :tours, :meta_description, :string
    add_column :tours, :photo_alts, :text
  end
end
