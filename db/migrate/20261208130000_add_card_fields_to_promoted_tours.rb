# Lets a post's booking buttons show as tour cards with a time bar (the "At a Glance" cards on a Travel Advisor guide):
# a line under the title, the visit length in hours and an optional badge such as "Most complete". A post whose
# buttons have hours shows cards; others keep plain buttons.
class AddCardFieldsToPromotedTours < ActiveRecord::Migration[8.1]
  def change
    add_column :promoted_tours, :subtitle, :string
    add_column :promoted_tours, :hours, :decimal, precision: 3, scale: 1
    add_column :promoted_tours, :badge, :string
  end
end
